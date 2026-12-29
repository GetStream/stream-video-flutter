// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_call_session_participant_stats_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryCallSessionParticipantStatsResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as QueryCallSessionParticipantStatsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryCallSessionParticipantStatsResponse &&
            (identical(other.callEndedAt, _this.callEndedAt) ||
                other.callEndedAt == _this.callEndedAt) &&
            const DeepCollectionEquality().equals(
              other.callEvents,
              _this.callEvents,
            ) &&
            (identical(other.callId, _this.callId) ||
                other.callId == _this.callId) &&
            (identical(other.callSessionId, _this.callSessionId) ||
                other.callSessionId == _this.callSessionId) &&
            (identical(other.callStartedAt, _this.callStartedAt) ||
                other.callStartedAt == _this.callStartedAt) &&
            (identical(other.callType, _this.callType) ||
                other.callType == _this.callType) &&
            (identical(other.counts, _this.counts) ||
                other.counts == _this.counts) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.next, _this.next) || other.next == _this.next) &&
            const DeepCollectionEquality().equals(
              other.participants,
              _this.participants,
            ) &&
            (identical(other.prev, _this.prev) || other.prev == _this.prev) &&
            (identical(other.tmpDataSource, _this.tmpDataSource) ||
                other.tmpDataSource == _this.tmpDataSource));
  }

  @override
  int get hashCode {
    final _this = this as QueryCallSessionParticipantStatsResponse;
    return Object.hash(
      runtimeType,
      _this.callEndedAt,
      const DeepCollectionEquality().hash(_this.callEvents),
      _this.callId,
      _this.callSessionId,
      _this.callStartedAt,
      _this.callType,
      _this.counts,
      _this.duration,
      _this.next,
      const DeepCollectionEquality().hash(_this.participants),
      _this.prev,
      _this.tmpDataSource,
    );
  }

  @override
  String toString() {
    final _this = this as QueryCallSessionParticipantStatsResponse;
    return 'QueryCallSessionParticipantStatsResponse(callEndedAt: ${_this.callEndedAt}, callEvents: ${_this.callEvents}, callId: ${_this.callId}, callSessionId: ${_this.callSessionId}, callStartedAt: ${_this.callStartedAt}, callType: ${_this.callType}, counts: ${_this.counts}, duration: ${_this.duration}, next: ${_this.next}, participants: ${_this.participants}, prev: ${_this.prev}, tmpDataSource: ${_this.tmpDataSource})';
  }
}
