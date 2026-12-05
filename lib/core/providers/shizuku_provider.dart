import 'dart:io';

import 'package:Aisupass/core/models/shizuku_status.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shizuku 权限桥接的通道名。
///
/// 与原生 `ShizukuBridge` 一一对应；不并入 Pigeon 契约是因为权限申请要处理
/// 异步回调（用户在 Shizuku 里点允许/拒绝），单独一条 MethodChannel 更内聚。
const String shizukuChannelName = 'org.supass.ai_su_pass/shizuku';

final MethodChannel _shizukuChannel = const MethodChannel(shizukuChannelName);

const ShizukuStatus _unavailable = ShizukuStatus(
  serviceRunning: false,
  granted: false,
  uid: -1,
  reason: ShizukuStatus.reasonNotInstalled,
);

/// 当前 Shizuku 状态：零副作用，只读 binder 与权限位。
///
/// 桌面端没有 Shizuku，固定返回「不可用」。
final FutureProvider<ShizukuStatus> shizukuStatusProvider =
    FutureProvider<ShizukuStatus>((ref) async {
      if (!Platform.isAndroid) return _unavailable;

      try {
        final Map<Object?, Object?>? raw = await _shizukuChannel
            .invokeMapMethod<Object?, Object?>('status');
        if (raw == null) return _unavailable;
        return ShizukuStatus(
          serviceRunning: raw['serviceRunning'] == true,
          granted: raw['granted'] == true,
          uid: (raw['uid'] as num?)?.toInt() ?? -1,
          reason: (raw['reason'] as String?) ?? '',
        );
      } catch (_) {
        // 原生未注册（桌面端 / 旧包）时按不可用处理，不把异常抛给界面。
        return _unavailable;
      }
    });

/// 申请 Shizuku 授权。
///
/// 授权对话框由 Shizuku 应用弹出，结果不会同步回到这里；界面在应用回到前台时
/// 会重新 invalidate [shizukuStatusProvider] 读取真实结果。
final Provider<Future<void> Function()> shizukuGrantProvider =
    Provider<Future<void> Function()>((ref) {
      return () async {
        if (!Platform.isAndroid) return;
        try {
          await _shizukuChannel.invokeMethod<void>('requestPermission');
        } catch (_) {
          // 原生未注册或调用失败：状态检测自然给出「不可用」，不额外打扰。
        }
      };
    });

/// 打开 Shizuku 应用（未安装、服务未启动时给用户一个明确入口）。
final Provider<Future<void> Function()> shizukuOpenAppProvider =
    Provider<Future<void> Function()>((ref) {
      return () async {
        if (!Platform.isAndroid) return;
        try {
          await _shizukuChannel.invokeMethod<void>('openApp');
        } catch (_) {
          // 跳转失败由界面提示兜底，不影响已给出的说明文字。
        }
      };
    });
