/// 命令通道：AI 工具执行命令、以及设备状态卡片所走的链路。
///
/// 两条通道互斥，由用户在设置里选择，选择结果持久化。
enum CommandChannel {
  /// 无线 ADB 自配对通道（uid=2000），同时提供常驻 pty 终端。
  adb,

  /// 应用内特权服务通道，不需要用户安装任何外部应用。
  stellar,

  /// Shizuku 授权通道。
  ///
  /// 用户在 Shizuku 里给本应用授权后，由 Shizuku 提供 shell（uid=2000）身份，
  /// 不需要再走无线调试配对。执行链路仍复用内置的 Stellar 特权服务：
  /// Shizuku 负责「授权并拉起服务」，Stellar 负责「带 pty 的命令执行」。
  shizuku;

  /// 解析存储值；无法识别时回落到 [CommandChannel.adb]。
  static CommandChannel fromName(String? value) {
    for (final CommandChannel item in CommandChannel.values) {
      if (item.name == value) return item;
    }
    return CommandChannel.adb;
  }
}
