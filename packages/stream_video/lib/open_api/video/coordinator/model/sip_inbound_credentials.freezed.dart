// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sip_inbound_credentials.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SipInboundCredentials {
  @override
  bool operator ==(Object other) {
    final _this = this as SipInboundCredentials;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SipInboundCredentials &&
            (identical(other.apiKey, _this.apiKey) ||
                other.apiKey == _this.apiKey) &&
            const DeepCollectionEquality().equals(
              other.callCustomData,
              _this.callCustomData,
            ) &&
            (identical(other.callId, _this.callId) ||
                other.callId == _this.callId) &&
            (identical(other.callType, _this.callType) ||
                other.callType == _this.callType) &&
            (identical(other.token, _this.token) ||
                other.token == _this.token) &&
            const DeepCollectionEquality().equals(
              other.userCustomData,
              _this.userCustomData,
            ) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as SipInboundCredentials;
    return Object.hash(
      runtimeType,
      _this.apiKey,
      const DeepCollectionEquality().hash(_this.callCustomData),
      _this.callId,
      _this.callType,
      _this.token,
      const DeepCollectionEquality().hash(_this.userCustomData),
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as SipInboundCredentials;
    return 'SipInboundCredentials(apiKey: ${_this.apiKey}, callCustomData: ${_this.callCustomData}, callId: ${_this.callId}, callType: ${_this.callType}, token: ${_this.token}, userCustomData: ${_this.userCustomData}, userId: ${_this.userId})';
  }
}
