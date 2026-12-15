// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_call_ring_state_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetCallRingStateResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as GetCallRingStateResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetCallRingStateResponse &&
            const DeepCollectionEquality().equals(
              other.acceptedBy,
              _this.acceptedBy,
            ) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.callEndedAt, _this.callEndedAt) ||
                other.callEndedAt == _this.callEndedAt) &&
            (identical(other.createdByUserId, _this.createdByUserId) ||
                other.createdByUserId == _this.createdByUserId) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            const DeepCollectionEquality().equals(
              other.missedBy,
              _this.missedBy,
            ) &&
            const DeepCollectionEquality().equals(
              other.rejectedBy,
              _this.rejectedBy,
            ) &&
            (identical(other.sessionEndedAt, _this.sessionEndedAt) ||
                other.sessionEndedAt == _this.sessionEndedAt) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.sessionStartedAt, _this.sessionStartedAt) ||
                other.sessionStartedAt == _this.sessionStartedAt));
  }

  @override
  int get hashCode {
    final _this = this as GetCallRingStateResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.acceptedBy),
      _this.callCid,
      _this.callEndedAt,
      _this.createdByUserId,
      _this.duration,
      const DeepCollectionEquality().hash(_this.missedBy),
      const DeepCollectionEquality().hash(_this.rejectedBy),
      _this.sessionEndedAt,
      _this.sessionId,
      _this.sessionStartedAt,
    );
  }

  @override
  String toString() {
    final _this = this as GetCallRingStateResponse;
    return 'GetCallRingStateResponse(acceptedBy: ${_this.acceptedBy}, callCid: ${_this.callCid}, callEndedAt: ${_this.callEndedAt}, createdByUserId: ${_this.createdByUserId}, duration: ${_this.duration}, missedBy: ${_this.missedBy}, rejectedBy: ${_this.rejectedBy}, sessionEndedAt: ${_this.sessionEndedAt}, sessionId: ${_this.sessionId}, sessionStartedAt: ${_this.sessionStartedAt})';
  }
}
