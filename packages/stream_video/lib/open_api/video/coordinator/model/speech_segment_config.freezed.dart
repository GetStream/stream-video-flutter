// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'speech_segment_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SpeechSegmentConfig {
  @override
  bool operator ==(Object other) {
    final _this = this as SpeechSegmentConfig;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SpeechSegmentConfig &&
            (identical(other.maxSpeechCaptionMs, _this.maxSpeechCaptionMs) ||
                other.maxSpeechCaptionMs == _this.maxSpeechCaptionMs) &&
            (identical(other.silenceDurationMs, _this.silenceDurationMs) ||
                other.silenceDurationMs == _this.silenceDurationMs));
  }

  @override
  int get hashCode {
    final _this = this as SpeechSegmentConfig;
    return Object.hash(
      runtimeType,
      _this.maxSpeechCaptionMs,
      _this.silenceDurationMs,
    );
  }

  @override
  String toString() {
    final _this = this as SpeechSegmentConfig;
    return 'SpeechSegmentConfig(maxSpeechCaptionMs: ${_this.maxSpeechCaptionMs}, silenceDurationMs: ${_this.silenceDurationMs})';
  }
}
