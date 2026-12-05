import 'package:Aisupass/features/update/data/services/apk_install_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// APK 安装桥提供者。无状态单例。
final Provider<ApkInstallService> apkInstallServiceProvider =
    Provider<ApkInstallService>((Ref ref) => const ApkInstallService());
