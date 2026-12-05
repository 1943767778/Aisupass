import 'package:flutter/foundation.dart';

/// Shizuku 授权的当前状态。
///
/// 这是「探测结论」，不产生任何副作用：读一次 binder 与权限位就够了，
/// 不在这里申请权限、也不拉起任何服务。
@immutable
class ShizukuStatus {
  const ShizukuStatus({
    required this.serviceRunning,
    required this.granted,
    required this.uid,
    required this.reason,
  });

  /// Shizuku 服务（binder）是否活着。
  final bool serviceRunning;

  /// 本应用是否已获得 Shizuku 授权。
  final bool granted;

  /// Shizuku 提供的身份 uid；`2000` = shell，`-1` = 未知。
  final int uid;

  /// 未就绪时的原因码；空串表示没有异常。
  final String reason;

  /// 没有探测到 Shizuku 服务：未安装或未启动。
  static const String reasonNotInstalled = 'notInstalled';

  /// 服务在跑，但本应用还没有被授权。
  static const String reasonNotGranted = 'notGranted';

  /// 可以当作 shell 通道使用。
  bool get ready => serviceRunning && granted && uid > 0;
}
