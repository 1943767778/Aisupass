import 'package:Aisupass/core/constants/app_links.dart';
import 'package:Aisupass/features/update/data/models/app_update_dto.dart';
import 'package:Aisupass/features/update/domain/enums/update_check_failure.dart';
import 'package:dio/dio.dart';

/// 检查更新过程中抛出的异常。
class UpdateCheckException implements Exception {
  const UpdateCheckException(this.failure, [this.detail]);

  final UpdateCheckFailure failure;

  /// 底层错误信息，仅用于日志，不直接展示。
  final String? detail;

  @override
  String toString() => 'UpdateCheckException(${failure.name}): ${detail ?? ''}';
}

/// 更新查询数据源：从新仓库的 GitHub Releases 拉取最新发行版。
///
/// 国内 `api.github.com` 经常超时，而高速代理只转发 GitHub 网页/附件、不转发
/// API，因此按「API（代理→直连）→ 代理读 releases/latest 跳转」的顺序探测。
/// 仓库尚无 Release（404）按「已是最新」处理，不再误报检查失败。
class UpdateQueryDatasource {
  const UpdateQueryDatasource({required this._dio});

  final Dio _dio;

  /// 拉取最新版本。
  Future<AppUpdateDto> fetchLatest() async {
    bool sawNotFound = false;

    for (final bool useProxy in <bool>[true, false]) {
      final String url = useProxy
          ? AppLinks.proxied(AppLinks.releasesApi)
          : AppLinks.releasesApi;
      try {
        final Response<dynamic> response = await _dio.get<dynamic>(
          url,
          options: Options(
            responseType: ResponseType.json,
            headers: <String, dynamic>{
              'Accept': 'application/vnd.github+json',
            },
            connectTimeout: Duration(seconds: useProxy ? 8 : 12),
            receiveTimeout: Duration(seconds: useProxy ? 8 : 12),
            validateStatus: (int? status) => status != null,
          ),
        );
        if (response.statusCode == 404) {
          sawNotFound = true;
          continue;
        }
        if (response.statusCode != null &&
            response.statusCode! >= 200 &&
            response.statusCode! < 300 &&
            response.data is Map<String, dynamic>) {
          return _parseApi(response.data as Map<String, dynamic>);
        }
      } on DioException catch (error) {
        if (error.response?.statusCode == 404) sawNotFound = true;
      }
    }

    // API 都不可用时，用代理读 releases/latest 的 302 跳转拿标签。
    final AppUpdateDto? fromPage = await _fetchViaProxyPage();
    if (fromPage != null) return fromPage;

    if (sawNotFound) {
      throw const UpdateCheckException(UpdateCheckFailure.noRelease);
    }
    throw const UpdateCheckException(UpdateCheckFailure.network);
  }

  /// 解析 GitHub Releases API 的 JSON。
  AppUpdateDto _parseApi(Map<String, dynamic> data) {
    final Object? tag = data['tag_name'];
    if (tag == null || tag.toString().trim().isEmpty) {
      throw const UpdateCheckException(UpdateCheckFailure.invalidResponse);
    }

    return AppUpdateDto.fromJson(<String, dynamic>{
      'tagName': tag.toString(),
      'body': data['body']?.toString() ?? '',
      'htmlUrl': data['html_url']?.toString() ?? '',
      'assetUrls': (data['assets'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map((Map<String, dynamic> asset) =>
              asset['browser_download_url']?.toString() ?? '')
          .where((String url) => url.isNotEmpty)
          .toList(growable: false),
    });
  }

  /// 代理网页兜底：只读取跳转标签，不下载页面资源。
  Future<AppUpdateDto?> _fetchViaProxyPage() async {
    const String page =
        'https://github.com/1943767778/Aisupass/releases/latest';
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        AppLinks.proxied(page),
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: false,
          validateStatus: (int? status) => status != null && status < 500,
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
        ),
      );

      String? tag;
      final String? location = response.headers.value('location');
      if (location != null) {
        final RegExpMatch? match = RegExp(r'/tag/([^/?#]+)').firstMatch(location);
        if (match != null) tag = Uri.decodeComponent(match.group(1)!);
      }
      if (tag == null && response.statusCode == 200 && response.data is String) {
        final RegExpMatch? match =
            RegExp(r'releases/tag/([^"?#<]+)').firstMatch(response.data as String);
        if (match != null) tag = Uri.decodeComponent(match.group(1)!);
      }
      if (tag == null || tag.trim().isEmpty) return null;

      return AppUpdateDto(
        tagName: tag.trim(),
        body: '',
        htmlUrl: '${AppLinks.repository}/releases/tag/${tag.trim()}',
        // 网页兜底拿不到附件直链；保持空列表，避免误报有更新却无法下载。
        assetUrls: const <String>[],
      );
    } on DioException {
      return null;
    }
  }
}
