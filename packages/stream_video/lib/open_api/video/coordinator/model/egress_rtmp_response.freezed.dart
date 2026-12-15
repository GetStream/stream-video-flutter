// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'egress_rtmp_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EgressRTMPResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as EgressRTMPResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EgressRTMPResponse &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.startedAt, _this.startedAt) ||
                other.startedAt == _this.startedAt) &&
            (identical(other.streamKey, _this.streamKey) ||
                other.streamKey == _this.streamKey) &&
            (identical(other.streamUrl, _this.streamUrl) ||
                other.streamUrl == _this.streamUrl));
  }

  @override
  int get hashCode {
    final _this = this as EgressRTMPResponse;
    return Object.hash(
      runtimeType,
      _this.name,
      _this.startedAt,
      _this.streamKey,
      _this.streamUrl,
    );
  }

  @override
  String toString() {
    final _this = this as EgressRTMPResponse;
    return 'EgressRTMPResponse(name: ${_this.name}, startedAt: ${_this.startedAt}, streamKey: ${_this.streamKey}, streamUrl: ${_this.streamUrl})';
  }
}
