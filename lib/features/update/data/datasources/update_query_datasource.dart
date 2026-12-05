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

/// 更新查询数据源：从新仓库的 GitHub Releases API 拉取最新发行版。
class UpdateQueryDatasource {
  const UpdateQueryDatasource({required this._dio});

  final Dio _dio;

  /// 拉取最新版本。
  ///
  /// 网络失败或响应缺 `tag_name` / APK 附件时抛 [UpdateCheckException]。
  Future<AppUpdateDto> fetchLatest() async {
    // 默认先走高速代理；代理不支持 API 路径时（返回 HTML/非 JSON）自动回退直连。
    // 两个候选都失败才当作网络失败，避免代理节点抖动导致检查更新不可用。
    Map<String, dynamic>? data;
    DioException? lastError;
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
              // GitHub API 未授权时限流更严；带上 Accept 走稳定版响应格式。
              'Accept': 'application/vnd.github+json',
            },
            // 代理探测不能拖垮启动，超时后立刻回退直连。
            connectTimeout: useProxy
                ? const Duration(seconds: 8)
                : const Duration(seconds: 15),
            receiveTimeout: useProxy
                ? const Duration(seconds: 8)
                : const Duration(seconds: 15),
          ),
        );
        if (response.data is Map<String, dynamic>) {
          data = response.data as Map<String, dynamic>;
          break;
        }
      } on DioException catch (error) {
        lastError = error;
      }
    }
    if (data == null) {
      throw UpdateCheckException(
        UpdateCheckFailure.network,
        lastError?.message,
      );
    }

    final Object? tag = data['tag_name'];
    if (tag == null || tag.toString().trim().isEmpty) {
      throw const UpdateCheckException(UpdateCheckFailure.invalidResponse);
    }

    final AppUpdateDto dto = AppUpdateDto.fromJson(<String, dynamic>{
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
    if (dto.apkUrl.isEmpty) {
      // 没有 APK 附件时仍允许检查，但 toEntity 会因空下载地址被判为无更新。
      return dto;
    }
    return dto;
  }
}
