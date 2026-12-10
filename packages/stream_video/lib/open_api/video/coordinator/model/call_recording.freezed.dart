// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_recording.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallRecording {
  @override
  bool operator ==(Object other) {
    final _this = this as CallRecording;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallRecording &&
            (identical(other.endTime, _this.endTime) ||
                other.endTime == _this.endTime) &&
            (identical(other.filename, _this.filename) ||
                other.filename == _this.filename) &&
            (identical(other.recordingType, _this.recordingType) ||
                other.recordingType == _this.recordingType) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.startTime, _this.startTime) ||
                other.startTime == _this.startTime) &&
            (identical(other.url, _this.url) || other.url == _this.url));
  }

  @override
  int get hashCode {
    final _this = this as CallRecording;
    return Object.hash(
      runtimeType,
      _this.endTime,
      _this.filename,
      _this.recordingType,
      _this.sessionId,
      _this.startTime,
      _this.url,
    );
  }

  @override
  String toString() {
    final _this = this as CallRecording;
    return 'CallRecording(endTime: ${_this.endTime}, filename: ${_this.filename}, recordingType: ${_this.recordingType}, sessionId: ${_this.sessionId}, startTime: ${_this.startTime}, url: ${_this.url})';
  }
}
