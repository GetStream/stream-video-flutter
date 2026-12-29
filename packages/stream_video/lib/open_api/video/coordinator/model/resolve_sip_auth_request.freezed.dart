// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resolve_sip_auth_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ResolveSipAuthRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as ResolveSipAuthRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ResolveSipAuthRequest &&
            (identical(other.fromHost, _this.fromHost) ||
                other.fromHost == _this.fromHost) &&
            (identical(other.sipCallerNumber, _this.sipCallerNumber) ||
                other.sipCallerNumber == _this.sipCallerNumber) &&
            (identical(other.sipTrunkNumber, _this.sipTrunkNumber) ||
                other.sipTrunkNumber == _this.sipTrunkNumber) &&
            (identical(other.sourceIp, _this.sourceIp) ||
                other.sourceIp == _this.sourceIp));
  }

  @override
  int get hashCode {
    final _this = this as ResolveSipAuthRequest;
    return Object.hash(
      runtimeType,
      _this.fromHost,
      _this.sipCallerNumber,
      _this.sipTrunkNumber,
      _this.sourceIp,
    );
  }

  @override
  String toString() {
    final _this = this as ResolveSipAuthRequest;
    return 'ResolveSipAuthRequest(fromHost: ${_this.fromHost}, sipCallerNumber: ${_this.sipCallerNumber}, sipTrunkNumber: ${_this.sipTrunkNumber}, sourceIp: ${_this.sourceIp})';
  }
}
