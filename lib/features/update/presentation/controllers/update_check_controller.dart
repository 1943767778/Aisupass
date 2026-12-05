import 'package:Aisupass/features/update/data/datasources/update_query_datasource.dart';
import 'package:Aisupass/features/update/domain/enums/update_check_failure.dart';
import 'package:Aisupass/features/update/domain/models/app_update.dart';
import 'package:Aisupass/features/update/presentation/providers/update_download_provider.dart';
import 'package:Aisupass/features/update/presentation/providers/update_query_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 检查更新的编排：拉取服务端最新版本并与本机版本比对。
///
/// 不持有 `BuildContext`、不弹提示；结果由调用方呈现。
class UpdateCheckController {
  UpdateCheckController({
    required this._ref,
    required this._version,
    required this._buildNumber,
  });

  final WidgetRef _ref;
  final String _version;
  final String _buildNumber;

  /// 返回需要提示的版本；已是最新时返回 null。
  ///
  /// 接口未配置、网络失败或响应无效时抛 `UpdateCheckException`。
  Future<AppUpdate?> check() async {
    // 无论启动自动检查还是设置页手动检查，都先清理「版本 <= 当前版本」的
    // 老安装包和当前版本安装包；清理失败不影响检查本身。
    try {
      await _ref
          .read(updateDownloadServiceProvider)
          .cleanOutdatedPacks(_version);
    } on Object {
      // 尽力而为。
    }

    // 每次都重新拉取，避免拿到上一次检查的缓存。
    _ref.invalidate(latestUpdateProvider);
    try {
      final AppUpdate latest = await _ref.read(latestUpdateProvider.future);
      return latest.isNewerThan(version: _version, buildNumber: _buildNumber)
          ? latest
          : null;
    } on UpdateCheckException catch (error) {
      // 仓库尚未发布 Release 不是错误，静默当作「已是最新」。
      if (error.failure == UpdateCheckFailure.noRelease) return null;
      rethrow;
    }
  }
}
