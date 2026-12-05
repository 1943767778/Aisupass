import 'dart:io';

import 'package:Aisupass/core/constants/app_links.dart';
import 'package:Aisupass/features/update/domain/models/app_update.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

/// 应用内更新的下载与本地包管理。
///
/// 只负责两件事：
/// 1. 把 release 附件下载到固定目录（可走代理，失败自动回退直链）；
/// 2. 启动时清理「版本 <= 当前版本」的旧更新包，避免越攒越多。
///
/// 不碰安装——安装与未知来源权限跳转交给原生 `ApkInstallBridge`。
class UpdateDownloadService {
  UpdateDownloadService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  /// 更新包存放目录名（位于外部存储根目录下）。
  static const String directoryName = 'Aisupass/updates';

  /// 下载文件名；版本号直接编进名字，便于按版本清理。
  static String fileNameFor(String version) => 'Aisupass-v$version.apk';

  /// 获取（必要时创建）更新包目录。
  ///
  /// 优先外部存储根目录，与 android res/xml/file_paths.xml 的
  /// `external-path` 对齐；拿不到时退回应用文档目录。
  Future<Directory> updateDirectory() async {
    final Directory base =
        await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final Directory dir = Directory('${base.path}/$directoryName');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// 已下载包的目标路径。
  Future<String> targetPath(String version) async {
    final Directory dir = await updateDirectory();
    return '${dir.path}/${fileNameFor(version)}';
  }

  /// 下载 APK，返回本地路径。
  ///
  /// [useProxy] 为真时先走 [AppLinks.proxied] 代理，网络失败自动回退直链；
  /// [onProgress] 回调收到的是 0~100 的整数百分比（服务端不给长度时为 -1）。
  Future<String> download({
    required String url,
    required String version,
    required bool useProxy,
    String? proxyPrefix,
    void Function(int percent)? onProgress,
  }) async {
    final String savePath = await targetPath(version);
    final String proxyUrl = AppLinks.proxied(url, prefix: proxyPrefix);

    if (useProxy && proxyUrl != url) {
      try {
        return await _downloadTo(proxyUrl, savePath, onProgress: onProgress);
      } on DioException {
        // 代理不可用时回退直链，用户无感。
      }
    }
    return _downloadTo(url, savePath, onProgress: onProgress);
  }

  Future<String> _downloadTo(
    String url,
    String savePath, {
    void Function(int percent)? onProgress,
  }) async {
    await _dio.download(
      url,
      savePath,
      onReceiveProgress: (int received, int total) {
        if (total <= 0) {
          onProgress?.call(-1);
        } else {
          onProgress?.call((received * 100 / total).clamp(0, 100).round());
        }
      },
      options: Options(
        followRedirects: true,
        validateStatus: (int? status) =>
            status != null && status >= 200 && status < 300,
      ),
      deleteOnError: true,
    );
    return savePath;
  }

  /// 删除所有「版本 <= [currentVersion]」的旧更新包，返回删除数量。
  ///
  /// 文件名解析不出版本的（例如用户手动放的）一律保留，避免误删。
  Future<int> cleanOutdatedPacks(String currentVersion) async {
    Directory dir;
    try {
      dir = await updateDirectory();
    } catch (_) {
      return 0;
    }

    final RegExp pattern = RegExp(r'^Aisupass-v(.+)\.apk$');
    int removed = 0;
    await for (final FileSystemEntity entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final String name = entity.uri.pathSegments.last;
      final RegExpMatch? match = pattern.firstMatch(name);
      if (match == null) continue;
      final String packVersion = match.group(1)!.trim();
      if (compareVersions(packVersion, currentVersion) <= 0) {
        try {
          await entity.delete();
          removed += 1;
        } catch (_) {
          // 单个文件删不掉不影响其余清理。
        }
      }
    }
    return removed;
  }
}
