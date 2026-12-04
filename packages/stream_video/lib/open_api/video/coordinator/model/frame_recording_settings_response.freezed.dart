// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'frame_recording_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FrameRecordingSettingsResponse {
  /// Create a copy of FrameRecordingSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FrameRecordingSettingsResponseCopyWith<FrameRecordingSettingsResponse>
  get copyWith =>
      _$FrameRecordingSettingsResponseCopyWithImpl<
        FrameRecordingSettingsResponse
      >(this as FrameRecordingSettingsResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as FrameRecordingSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FrameRecordingSettingsResponse &&
            (identical(
                  other.captureIntervalInSeconds,
                  _this.captureIntervalInSeconds,
                ) ||
                other.captureIntervalInSeconds ==
                    _this.captureIntervalInSeconds) &&
            (identical(other.mode, _this.mode) || other.mode == _this.mode) &&
            (identical(other.quality, _this.quality) ||
                other.quality == _this.quality));
  }

  @override
  int get hashCode {
    final _this = this as FrameRecordingSettingsResponse;
    return Object.hash(
      runtimeType,
      _this.captureIntervalInSeconds,
      _this.mode,
      _this.quality,
    );
  }

  @override
  String toString() {
    final _this = this as FrameRecordingSettingsResponse;
    return 'FrameRecordingSettingsResponse(captureIntervalInSeconds: ${_this.captureIntervalInSeconds}, mode: ${_this.mode}, quality: ${_this.quality})';
  }
}

/// @nodoc
abstract mixin class $FrameRecordingSettingsResponseCopyWith<$Res> {
  factory $FrameRecordingSettingsResponseCopyWith(
    FrameRecordingSettingsResponse value,
    $Res Function(FrameRecordingSettingsResponse) _then,
  ) = _$FrameRecordingSettingsResponseCopyWithImpl;
  @useResult
  $Res call({
    int captureIntervalInSeconds,
    FeatureActivationMode mode,
    String? quality,
  });
}

/// @nodoc
class _$FrameRecordingSettingsResponseCopyWithImpl<$Res>
    implements $FrameRecordingSettingsResponseCopyWith<$Res> {
  _$FrameRecordingSettingsResponseCopyWithImpl(this._self, this._then);

  final FrameRecordingSettingsResponse _self;
  final $Res Function(FrameRecordingSettingsResponse) _then;

  /// Create a copy of FrameRecordingSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? captureIntervalInSeconds = null,
    Object? mode = null,
    Object? quality = freezed,
  }) {
    return _then(
      FrameRecordingSettingsResponse(
        captureIntervalInSeconds: null == captureIntervalInSeconds
            ? _self.captureIntervalInSeconds
            : captureIntervalInSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        mode: null == mode
            ? _self.mode
            : mode // ignore: cast_nullable_to_non_nullable
                  as FeatureActivationMode,
        quality: freezed == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
