import 'package:Aisupass/features/update/domain/models/app_update.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_update_dto.freezed.dart';
part 'app_update_dto.g.dart';

/// GitHub Releases API 的最新发行版响应体（只取需要用的字段）。
///
/// `GET /repos/{owner}/{repo}/releases/latest` 返回：
/// `{"tag_name":"1.0.2","body":"更新说明","html_url":"...",
/// "assets":[{"name":"app-release.apk","browser_download_url":"..."}]}`。
@freezed
abstract class AppUpdateDto with _$AppUpdateDto {
  const AppUpdateDto._();

  const factory AppUpdateDto({
    @Default('') String tagName,
    @Default('') String body,
    @Default('') String htmlUrl,
    @Default(<String>[]) List<String> assetUrls,
  }) = _AppUpdateDto;

  factory AppUpdateDto.fromJson(Map<String, dynamic> json) =>
      _$AppUpdateDtoFromJson(json);

  /// 从 assets 的浏览器下载地址中挑出 APK 附件。
  ///
  /// 找不到 `.apk` 时退化为第一个附件，交由上层按空地址处理。
  String get apkUrl {
    for (final String url in assetUrls) {
      if (url.toLowerCase().contains('.apk')) return url;
    }
    return assetUrls.isEmpty ? '' : assetUrls.first;
  }

  AppUpdate toEntity() => AppUpdate(
    // tag 常带 `v` 前缀（v1.2.3），比较时统一去掉。
    version: tagName.trim().replaceFirst(RegExp(r'^v'), ''),
    downloadUrl: apkUrl,
    notes: body.trim(),
    releaseUrl: htmlUrl.trim(),
    force: false,
  );
}
