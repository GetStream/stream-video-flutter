// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_call_participant_sessions_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryCallParticipantSessionsResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as QueryCallParticipantSessionsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryCallParticipantSessionsResponse &&
            (identical(other.callId, _this.callId) ||
                other.callId == _this.callId) &&
            (identical(other.callSessionId, _this.callSessionId) ||
                other.callSessionId == _this.callSessionId) &&
            (identical(other.callType, _this.callType) ||
                other.callType == _this.callType) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.next, _this.next) || other.next == _this.next) &&
            const DeepCollectionEquality().equals(
              other.participantsSessions,
              _this.participantsSessions,
            ) &&
            (identical(other.prev, _this.prev) || other.prev == _this.prev) &&
            (identical(other.session, _this.session) ||
                other.session == _this.session) &&
            (identical(
                  other.totalParticipantDuration,
                  _this.totalParticipantDuration,
                ) ||
                other.totalParticipantDuration ==
                    _this.totalParticipantDuration) &&
            (identical(
                  other.totalParticipantSessions,
                  _this.totalParticipantSessions,
                ) ||
                other.totalParticipantSessions ==
                    _this.totalParticipantSessions));
  }

  @override
  int get hashCode {
    final _this = this as QueryCallParticipantSessionsResponse;
    return Object.hash(
      runtimeType,
      _this.callId,
      _this.callSessionId,
      _this.callType,
      _this.duration,
      _this.next,
      const DeepCollectionEquality().hash(_this.participantsSessions),
      _this.prev,
      _this.session,
      _this.totalParticipantDuration,
      _this.totalParticipantSessions,
    );
  }

  @override
  String toString() {
    final _this = this as QueryCallParticipantSessionsResponse;
    return 'QueryCallParticipantSessionsResponse(callId: ${_this.callId}, callSessionId: ${_this.callSessionId}, callType: ${_this.callType}, duration: ${_this.duration}, next: ${_this.next}, participantsSessions: ${_this.participantsSessions}, prev: ${_this.prev}, session: ${_this.session}, totalParticipantDuration: ${_this.totalParticipantDuration}, totalParticipantSessions: ${_this.totalParticipantSessions})';
  }
}
