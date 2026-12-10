// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resolve_sip_inbound_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ResolveSipInboundRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as ResolveSipInboundRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ResolveSipInboundRequest &&
            (identical(other.challenge, _this.challenge) ||
                other.challenge == _this.challenge) &&
            (identical(other.routingNumber, _this.routingNumber) ||
                other.routingNumber == _this.routingNumber) &&
            (identical(other.sipCallerNumber, _this.sipCallerNumber) ||
                other.sipCallerNumber == _this.sipCallerNumber) &&
            const DeepCollectionEquality().equals(
              other.sipHeaders,
              _this.sipHeaders,
            ) &&
            (identical(other.sipTrunkNumber, _this.sipTrunkNumber) ||
                other.sipTrunkNumber == _this.sipTrunkNumber) &&
            (identical(other.trunkId, _this.trunkId) ||
                other.trunkId == _this.trunkId));
  }

  @override
  int get hashCode {
    final _this = this as ResolveSipInboundRequest;
    return Object.hash(
      runtimeType,
      _this.challenge,
      _this.routingNumber,
      _this.sipCallerNumber,
      const DeepCollectionEquality().hash(_this.sipHeaders),
      _this.sipTrunkNumber,
      _this.trunkId,
    );
  }

  @override
  String toString() {
    final _this = this as ResolveSipInboundRequest;
    return 'ResolveSipInboundRequest(challenge: ${_this.challenge}, routingNumber: ${_this.routingNumber}, sipCallerNumber: ${_this.sipCallerNumber}, sipHeaders: ${_this.sipHeaders}, sipTrunkNumber: ${_this.sipTrunkNumber}, trunkId: ${_this.trunkId})';
  }
}
