// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_update_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppUpdateDto {

 String get tagName; String get body; String get htmlUrl; List<String> get assetUrls;
/// Create a copy of AppUpdateDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUpdateDtoCopyWith<AppUpdateDto> get copyWith => _$AppUpdateDtoCopyWithImpl<AppUpdateDto>(this as AppUpdateDto, _$identity);

  /// Serializes this AppUpdateDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateDto&&(identical(other.tagName, tagName) || other.tagName == tagName)&&(identical(other.body, body) || other.body == body)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&const DeepCollectionEquality().equals(other.assetUrls, assetUrls));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tagName,body,htmlUrl,const DeepCollectionEquality().hash(assetUrls));

@override
String toString() {
  return 'AppUpdateDto(tagName: $tagName, body: $body, htmlUrl: $htmlUrl, assetUrls: $assetUrls)';
}


}

/// @nodoc
abstract mixin class $AppUpdateDtoCopyWith<$Res>  {
  factory $AppUpdateDtoCopyWith(AppUpdateDto value, $Res Function(AppUpdateDto) _then) = _$AppUpdateDtoCopyWithImpl;
@useResult
$Res call({
 String tagName, String body, String htmlUrl, List<String> assetUrls
});




}
/// @nodoc
class _$AppUpdateDtoCopyWithImpl<$Res>
    implements $AppUpdateDtoCopyWith<$Res> {
  _$AppUpdateDtoCopyWithImpl(this._self, this._then);

  final AppUpdateDto _self;
  final $Res Function(AppUpdateDto) _then;

/// Create a copy of AppUpdateDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tagName = null,Object? body = null,Object? htmlUrl = null,Object? assetUrls = null,}) {
  return _then(_self.copyWith(
tagName: null == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,assetUrls: null == assetUrls ? _self.assetUrls : assetUrls // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AppUpdateDto].
extension AppUpdateDtoPatterns on AppUpdateDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppUpdateDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppUpdateDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppUpdateDto value)  $default,){
final _that = this;
switch (_that) {
case _AppUpdateDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppUpdateDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppUpdateDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tagName,  String body,  String htmlUrl,  List<String> assetUrls)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppUpdateDto() when $default != null:
return $default(_that.tagName,_that.body,_that.htmlUrl,_that.assetUrls);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tagName,  String body,  String htmlUrl,  List<String> assetUrls)  $default,) {final _that = this;
switch (_that) {
case _AppUpdateDto():
return $default(_that.tagName,_that.body,_that.htmlUrl,_that.assetUrls);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tagName,  String body,  String htmlUrl,  List<String> assetUrls)?  $default,) {final _that = this;
switch (_that) {
case _AppUpdateDto() when $default != null:
return $default(_that.tagName,_that.body,_that.htmlUrl,_that.assetUrls);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppUpdateDto extends AppUpdateDto {
  const _AppUpdateDto({this.tagName = '', this.body = '', this.htmlUrl = '', this.assetUrls = const <String>[]}): super._();
  factory _AppUpdateDto.fromJson(Map<String, dynamic> json) => _$AppUpdateDtoFromJson(json);

@override@JsonKey() final  String tagName;
@override@JsonKey() final  String body;
@override@JsonKey() final  String htmlUrl;
@override@JsonKey() final  List<String> assetUrls;

/// Create a copy of AppUpdateDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppUpdateDtoCopyWith<_AppUpdateDto> get copyWith => __$AppUpdateDtoCopyWithImpl<_AppUpdateDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppUpdateDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppUpdateDto&&(identical(other.tagName, tagName) || other.tagName == tagName)&&(identical(other.body, body) || other.body == body)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&const DeepCollectionEquality().equals(other.assetUrls, assetUrls));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tagName,body,htmlUrl,const DeepCollectionEquality().hash(assetUrls));

@override
String toString() {
  return 'AppUpdateDto(tagName: $tagName, body: $body, htmlUrl: $htmlUrl, assetUrls: $assetUrls)';
}


}

/// @nodoc
abstract mixin class _$AppUpdateDtoCopyWith<$Res> implements $AppUpdateDtoCopyWith<$Res> {
  factory _$AppUpdateDtoCopyWith(_AppUpdateDto value, $Res Function(_AppUpdateDto) _then) = __$AppUpdateDtoCopyWithImpl;
@override @useResult
$Res call({
 String tagName, String body, String htmlUrl, List<String> assetUrls
});




}
/// @nodoc
class __$AppUpdateDtoCopyWithImpl<$Res>
    implements _$AppUpdateDtoCopyWith<$Res> {
  __$AppUpdateDtoCopyWithImpl(this._self, this._then);

  final _AppUpdateDto _self;
  final $Res Function(_AppUpdateDto) _then;

/// Create a copy of AppUpdateDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tagName = null,Object? body = null,Object? htmlUrl = null,Object? assetUrls = null,}) {
  return _then(_AppUpdateDto(
tagName: null == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,assetUrls: null == assetUrls ? _self.assetUrls : assetUrls // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
