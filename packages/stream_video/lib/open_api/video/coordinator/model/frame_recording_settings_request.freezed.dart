// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'frame_recording_settings_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FrameRecordingSettingsRequest {
  /// Create a copy of FrameRecordingSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FrameRecordingSettingsRequestCopyWith<FrameRecordingSettingsRequest>
  get copyWith =>
      _$FrameRecordingSettingsRequestCopyWithImpl<
        FrameRecordingSettingsRequest
      >(this as FrameRecordingSettingsRequest, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as FrameRecordingSettingsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FrameRecordingSettingsRequest &&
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
    final _this = this as FrameRecordingSettingsRequest;
    return Object.hash(
      runtimeType,
      _this.captureIntervalInSeconds,
      _this.mode,
      _this.quality,
    );
  }

  @override
  String toString() {
    final _this = this as FrameRecordingSettingsRequest;
    return 'FrameRecordingSettingsRequest(captureIntervalInSeconds: ${_this.captureIntervalInSeconds}, mode: ${_this.mode}, quality: ${_this.quality})';
  }
}

/// @nodoc
abstract mixin class $FrameRecordingSettingsRequestCopyWith<$Res> {
  factory $FrameRecordingSettingsRequestCopyWith(
    FrameRecordingSettingsRequest value,
    $Res Function(FrameRecordingSettingsRequest) _then,
  ) = _$FrameRecordingSettingsRequestCopyWithImpl;
  @useResult
  $Res call({
    int captureIntervalInSeconds,
    FeatureActivationMode mode,
    FrameRecordingSettingsRequestQuality? quality,
  });
}

/// @nodoc
class _$FrameRecordingSettingsRequestCopyWithImpl<$Res>
    implements $FrameRecordingSettingsRequestCopyWith<$Res> {
  _$FrameRecordingSettingsRequestCopyWithImpl(this._self, this._then);

  final FrameRecordingSettingsRequest _self;
  final $Res Function(FrameRecordingSettingsRequest) _then;

  /// Create a copy of FrameRecordingSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? captureIntervalInSeconds = null,
    Object? mode = null,
    Object? quality = freezed,
  }) {
    return _then(
      FrameRecordingSettingsRequest(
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
                  as FrameRecordingSettingsRequestQuality?,
      ),
    );
  }
}
