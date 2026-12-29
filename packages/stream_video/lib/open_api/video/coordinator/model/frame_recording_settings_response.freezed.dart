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
