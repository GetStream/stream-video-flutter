// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'start_closed_captions_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StartClosedCaptionsRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as StartClosedCaptionsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StartClosedCaptionsRequest &&
            (identical(other.enableTranscription, _this.enableTranscription) ||
                other.enableTranscription == _this.enableTranscription) &&
            (identical(other.externalStorage, _this.externalStorage) ||
                other.externalStorage == _this.externalStorage) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.speechSegmentConfig, _this.speechSegmentConfig) ||
                other.speechSegmentConfig == _this.speechSegmentConfig));
  }

  @override
  int get hashCode {
    final _this = this as StartClosedCaptionsRequest;
    return Object.hash(
      runtimeType,
      _this.enableTranscription,
      _this.externalStorage,
      _this.language,
      _this.speechSegmentConfig,
    );
  }

  @override
  String toString() {
    final _this = this as StartClosedCaptionsRequest;
    return 'StartClosedCaptionsRequest(enableTranscription: ${_this.enableTranscription}, externalStorage: ${_this.externalStorage}, language: ${_this.language}, speechSegmentConfig: ${_this.speechSegmentConfig})';
  }
}
