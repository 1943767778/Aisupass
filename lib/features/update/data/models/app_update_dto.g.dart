// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_update_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppUpdateDto _$AppUpdateDtoFromJson(Map<String, dynamic> json) =>
    _AppUpdateDto(
      tagName: json['tagName'] as String? ?? '',
      body: json['body'] as String? ?? '',
      htmlUrl: json['htmlUrl'] as String? ?? '',
      assetUrls:
          (json['assetUrls'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$AppUpdateDtoToJson(_AppUpdateDto instance) =>
    <String, dynamic>{
      'tagName': instance.tagName,
      'body': instance.body,
      'htmlUrl': instance.htmlUrl,
      'assetUrls': instance.assetUrls,
    };
