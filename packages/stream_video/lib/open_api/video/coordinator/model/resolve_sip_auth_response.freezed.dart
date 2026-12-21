// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resolve_sip_auth_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ResolveSipAuthResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as ResolveSipAuthResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ResolveSipAuthResponse &&
            (identical(other.authResult, _this.authResult) ||
                other.authResult == _this.authResult) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.password, _this.password) ||
                other.password == _this.password) &&
            (identical(other.trunkId, _this.trunkId) ||
                other.trunkId == _this.trunkId) &&
            (identical(other.username, _this.username) ||
                other.username == _this.username));
  }

  @override
  int get hashCode {
    final _this = this as ResolveSipAuthResponse;
    return Object.hash(
      runtimeType,
      _this.authResult,
      _this.duration,
      _this.password,
      _this.trunkId,
      _this.username,
    );
  }

  @override
  String toString() {
    final _this = this as ResolveSipAuthResponse;
    return 'ResolveSipAuthResponse(authResult: ${_this.authResult}, duration: ${_this.duration}, password: ${_this.password}, trunkId: ${_this.trunkId}, username: ${_this.username})';
  }
}
