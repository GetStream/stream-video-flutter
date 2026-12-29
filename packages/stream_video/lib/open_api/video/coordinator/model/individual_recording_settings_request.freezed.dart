// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'individual_recording_settings_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$IndividualRecordingSettingsRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as IndividualRecordingSettingsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IndividualRecordingSettingsRequest &&
            (identical(other.mode, _this.mode) || other.mode == _this.mode) &&
            const DeepCollectionEquality().equals(
              other.outputTypes,
              _this.outputTypes,
            ));
  }

  @override
  int get hashCode {
    final _this = this as IndividualRecordingSettingsRequest;
    return Object.hash(
      runtimeType,
      _this.mode,
      const DeepCollectionEquality().hash(_this.outputTypes),
    );
  }

  @override
  String toString() {
    final _this = this as IndividualRecordingSettingsRequest;
    return 'IndividualRecordingSettingsRequest(mode: ${_this.mode}, outputTypes: ${_this.outputTypes})';
  }
}
