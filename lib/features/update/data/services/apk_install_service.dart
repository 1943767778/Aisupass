import 'package:flutter/services.dart';

/// 原生 APK 安装桥的 Dart 侧封装。
///
/// 与 Kotlin `ApkInstallBridge` 一一对应。安装结果由系统 toast 呈现，
/// 这里只反映「intent 是否成功发出」与权限状态。
class ApkInstallService {
  const ApkInstallService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(_channelName);

  static const String _channelName = 'org.supass.ai_su_pass/apk_install';

  final MethodChannel _channel;

  /// 请求系统安装器安装 [path] 指向的 APK；返回 intent 是否发出。
  Future<bool> install(String path) async {
    final bool? ok = await _channel.invokeMethod<bool>(
      'install',
      <String, dynamic>{'path': path},
    );
    return ok ?? false;
  }

  /// 是否已具备安装未知来源应用的权限。
  Future<bool> canInstallUnknownApps() async {
    final bool? ok = await _channel.invokeMethod<bool>('canInstallUnknownApps');
    return ok ?? false;
  }

  /// 打开「安装未知应用」权限设置页；返回是否成功跳转。
  Future<bool> openUnknownSourceSettings() async {
    final bool? ok = await _channel.invokeMethod<bool>(
      'openUnknownSourceSettings',
    );
    return ok ?? false;
  }
}
