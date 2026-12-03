// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'layout_settings_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LayoutSettingsRequest {
  /// Create a copy of LayoutSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LayoutSettingsRequestCopyWith<LayoutSettingsRequest> get copyWith =>
      _$LayoutSettingsRequestCopyWithImpl<LayoutSettingsRequest>(
        this as LayoutSettingsRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as LayoutSettingsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LayoutSettingsRequest &&
            (identical(other.detectOrientation, _this.detectOrientation) ||
                other.detectOrientation == _this.detectOrientation) &&
            (identical(other.externalAppUrl, _this.externalAppUrl) ||
                other.externalAppUrl == _this.externalAppUrl) &&
            (identical(other.externalCssUrl, _this.externalCssUrl) ||
                other.externalCssUrl == _this.externalCssUrl) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            const DeepCollectionEquality().equals(
              other.options,
              _this.options,
            ));
  }

  @override
  int get hashCode {
    final _this = this as LayoutSettingsRequest;
    return Object.hash(
      runtimeType,
      _this.detectOrientation,
      _this.externalAppUrl,
      _this.externalCssUrl,
      _this.name,
      const DeepCollectionEquality().hash(_this.options),
    );
  }

  @override
  String toString() {
    final _this = this as LayoutSettingsRequest;
    return 'LayoutSettingsRequest(detectOrientation: ${_this.detectOrientation}, externalAppUrl: ${_this.externalAppUrl}, externalCssUrl: ${_this.externalCssUrl}, name: ${_this.name}, options: ${_this.options})';
  }
}

/// @nodoc
abstract mixin class $LayoutSettingsRequestCopyWith<$Res> {
  factory $LayoutSettingsRequestCopyWith(
    LayoutSettingsRequest value,
    $Res Function(LayoutSettingsRequest) _then,
  ) = _$LayoutSettingsRequestCopyWithImpl;
  @useResult
  $Res call({
    bool? detectOrientation,
    String? externalAppUrl,
    String? externalCssUrl,
    LayoutName name,
    Map<String, Object?>? options,
  });
}

/// @nodoc
class _$LayoutSettingsRequestCopyWithImpl<$Res>
    implements $LayoutSettingsRequestCopyWith<$Res> {
  _$LayoutSettingsRequestCopyWithImpl(this._self, this._then);

  final LayoutSettingsRequest _self;
  final $Res Function(LayoutSettingsRequest) _then;

  /// Create a copy of LayoutSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? detectOrientation = freezed,
    Object? externalAppUrl = freezed,
    Object? externalCssUrl = freezed,
    Object? name = null,
    Object? options = freezed,
  }) {
    return _then(
      LayoutSettingsRequest(
        detectOrientation: freezed == detectOrientation
            ? _self.detectOrientation
            : detectOrientation // ignore: cast_nullable_to_non_nullable
                  as bool?,
        externalAppUrl: freezed == externalAppUrl
            ? _self.externalAppUrl
            : externalAppUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        externalCssUrl: freezed == externalCssUrl
            ? _self.externalCssUrl
            : externalCssUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as LayoutName,
        options: freezed == options
            ? _self.options
            : options // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
      ),
    );
  }
}
