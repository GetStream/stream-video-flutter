// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_call_session_participant_stats_timeline_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryCallSessionParticipantStatsTimelineResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as QueryCallSessionParticipantStatsTimelineResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryCallSessionParticipantStatsTimelineResponse &&
            (identical(other.callId, _this.callId) ||
                other.callId == _this.callId) &&
            (identical(other.callSessionId, _this.callSessionId) ||
                other.callSessionId == _this.callSessionId) &&
            (identical(other.callType, _this.callType) ||
                other.callType == _this.callType) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            const DeepCollectionEquality().equals(other.events, _this.events) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as QueryCallSessionParticipantStatsTimelineResponse;
    return Object.hash(
      runtimeType,
      _this.callId,
      _this.callSessionId,
      _this.callType,
      _this.duration,
      const DeepCollectionEquality().hash(_this.events),
      _this.userId,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as QueryCallSessionParticipantStatsTimelineResponse;
    return 'QueryCallSessionParticipantStatsTimelineResponse(callId: ${_this.callId}, callSessionId: ${_this.callSessionId}, callType: ${_this.callType}, duration: ${_this.duration}, events: ${_this.events}, userId: ${_this.userId}, userSessionId: ${_this.userSessionId})';
  }
}
