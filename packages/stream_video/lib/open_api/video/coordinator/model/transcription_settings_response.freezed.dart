// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transcription_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TranscriptionSettingsResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as TranscriptionSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TranscriptionSettingsResponse &&
            (identical(other.closedCaptionMode, _this.closedCaptionMode) ||
                other.closedCaptionMode == _this.closedCaptionMode) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.mode, _this.mode) || other.mode == _this.mode) &&
            (identical(other.speechSegmentConfig, _this.speechSegmentConfig) ||
                other.speechSegmentConfig == _this.speechSegmentConfig) &&
            (identical(other.translation, _this.translation) ||
                other.translation == _this.translation));
  }

  @override
  int get hashCode {
    final _this = this as TranscriptionSettingsResponse;
    return Object.hash(
      runtimeType,
      _this.closedCaptionMode,
      _this.language,
      _this.mode,
      _this.speechSegmentConfig,
      _this.translation,
    );
  }

  @override
  String toString() {
    final _this = this as TranscriptionSettingsResponse;
    return 'TranscriptionSettingsResponse(closedCaptionMode: ${_this.closedCaptionMode}, language: ${_this.language}, mode: ${_this.mode}, speechSegmentConfig: ${_this.speechSegmentConfig}, translation: ${_this.translation})';
  }
}
