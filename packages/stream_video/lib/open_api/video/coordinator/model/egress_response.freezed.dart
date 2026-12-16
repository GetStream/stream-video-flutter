// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'egress_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EgressResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as EgressResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EgressResponse &&
            (identical(other.broadcasting, _this.broadcasting) ||
                other.broadcasting == _this.broadcasting) &&
            (identical(other.compositeRecording, _this.compositeRecording) ||
                other.compositeRecording == _this.compositeRecording) &&
            (identical(other.frameRecording, _this.frameRecording) ||
                other.frameRecording == _this.frameRecording) &&
            (identical(other.hls, _this.hls) || other.hls == _this.hls) &&
            (identical(other.individualRecording, _this.individualRecording) ||
                other.individualRecording == _this.individualRecording) &&
            (identical(other.rawRecording, _this.rawRecording) ||
                other.rawRecording == _this.rawRecording) &&
            const DeepCollectionEquality().equals(other.rtmps, _this.rtmps));
  }

  @override
  int get hashCode {
    final _this = this as EgressResponse;
    return Object.hash(
      runtimeType,
      _this.broadcasting,
      _this.compositeRecording,
      _this.frameRecording,
      _this.hls,
      _this.individualRecording,
      _this.rawRecording,
      const DeepCollectionEquality().hash(_this.rtmps),
    );
  }

  @override
  String toString() {
    final _this = this as EgressResponse;
    return 'EgressResponse(broadcasting: ${_this.broadcasting}, compositeRecording: ${_this.compositeRecording}, frameRecording: ${_this.frameRecording}, hls: ${_this.hls}, individualRecording: ${_this.individualRecording}, rawRecording: ${_this.rawRecording}, rtmps: ${_this.rtmps})';
  }
}
