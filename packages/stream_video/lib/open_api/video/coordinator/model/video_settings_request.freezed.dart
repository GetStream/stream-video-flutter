// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'video_settings_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VideoSettingsRequest {
  /// Create a copy of VideoSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VideoSettingsRequestCopyWith<VideoSettingsRequest> get copyWith =>
      _$VideoSettingsRequestCopyWithImpl<VideoSettingsRequest>(
        this as VideoSettingsRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as VideoSettingsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VideoSettingsRequest &&
            (identical(
                  other.accessRequestEnabled,
                  _this.accessRequestEnabled,
                ) ||
                other.accessRequestEnabled == _this.accessRequestEnabled) &&
            (identical(other.cameraDefaultOn, _this.cameraDefaultOn) ||
                other.cameraDefaultOn == _this.cameraDefaultOn) &&
            (identical(other.cameraFacing, _this.cameraFacing) ||
                other.cameraFacing == _this.cameraFacing) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            (identical(other.targetResolution, _this.targetResolution) ||
                other.targetResolution == _this.targetResolution));
  }

  @override
  int get hashCode {
    final _this = this as VideoSettingsRequest;
    return Object.hash(
      runtimeType,
      _this.accessRequestEnabled,
      _this.cameraDefaultOn,
      _this.cameraFacing,
      _this.enabled,
      _this.targetResolution,
    );
  }

  @override
  String toString() {
    final _this = this as VideoSettingsRequest;
    return 'VideoSettingsRequest(accessRequestEnabled: ${_this.accessRequestEnabled}, cameraDefaultOn: ${_this.cameraDefaultOn}, cameraFacing: ${_this.cameraFacing}, enabled: ${_this.enabled}, targetResolution: ${_this.targetResolution})';
  }
}

/// @nodoc
abstract mixin class $VideoSettingsRequestCopyWith<$Res> {
  factory $VideoSettingsRequestCopyWith(
    VideoSettingsRequest value,
    $Res Function(VideoSettingsRequest) _then,
  ) = _$VideoSettingsRequestCopyWithImpl;
  @useResult
  $Res call({
    bool? accessRequestEnabled,
    bool? cameraDefaultOn,
    CameraFacing? cameraFacing,
    bool? enabled,
    TargetResolution? targetResolution,
  });
}

/// @nodoc
class _$VideoSettingsRequestCopyWithImpl<$Res>
    implements $VideoSettingsRequestCopyWith<$Res> {
  _$VideoSettingsRequestCopyWithImpl(this._self, this._then);

  final VideoSettingsRequest _self;
  final $Res Function(VideoSettingsRequest) _then;

  /// Create a copy of VideoSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessRequestEnabled = freezed,
    Object? cameraDefaultOn = freezed,
    Object? cameraFacing = freezed,
    Object? enabled = freezed,
    Object? targetResolution = freezed,
  }) {
    return _then(
      VideoSettingsRequest(
        accessRequestEnabled: freezed == accessRequestEnabled
            ? _self.accessRequestEnabled
            : accessRequestEnabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        cameraDefaultOn: freezed == cameraDefaultOn
            ? _self.cameraDefaultOn
            : cameraDefaultOn // ignore: cast_nullable_to_non_nullable
                  as bool?,
        cameraFacing: freezed == cameraFacing
            ? _self.cameraFacing
            : cameraFacing // ignore: cast_nullable_to_non_nullable
                  as CameraFacing?,
        enabled: freezed == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        targetResolution: freezed == targetResolution
            ? _self.targetResolution
            : targetResolution // ignore: cast_nullable_to_non_nullable
                  as TargetResolution?,
      ),
    );
  }
}
