import 'package:Aisupass/features/update/data/services/update_download_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 应用内更新下载服务的提供者。无状态、进程内单例即可。
final Provider<UpdateDownloadService> updateDownloadServiceProvider =
    Provider<UpdateDownloadService>((Ref ref) => UpdateDownloadService());
