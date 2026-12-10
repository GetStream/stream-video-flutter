// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'start_transcription_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StartTranscriptionRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as StartTranscriptionRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StartTranscriptionRequest &&
            (identical(
                  other.enableClosedCaptions,
                  _this.enableClosedCaptions,
                ) ||
                other.enableClosedCaptions == _this.enableClosedCaptions) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(
                  other.transcriptionExternalStorage,
                  _this.transcriptionExternalStorage,
                ) ||
                other.transcriptionExternalStorage ==
                    _this.transcriptionExternalStorage));
  }

  @override
  int get hashCode {
    final _this = this as StartTranscriptionRequest;
    return Object.hash(
      runtimeType,
      _this.enableClosedCaptions,
      _this.language,
      _this.transcriptionExternalStorage,
    );
  }

  @override
  String toString() {
    final _this = this as StartTranscriptionRequest;
    return 'StartTranscriptionRequest(enableClosedCaptions: ${_this.enableClosedCaptions}, language: ${_this.language}, transcriptionExternalStorage: ${_this.transcriptionExternalStorage})';
  }
}
