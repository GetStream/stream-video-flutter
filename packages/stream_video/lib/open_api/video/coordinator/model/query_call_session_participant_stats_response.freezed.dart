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
  /// Create a copy of QueryCallSessionParticipantStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryCallSessionParticipantStatsResponseCopyWith<
    QueryCallSessionParticipantStatsResponse
  >
  get copyWith =>
      _$QueryCallSessionParticipantStatsResponseCopyWithImpl<
        QueryCallSessionParticipantStatsResponse
      >(this as QueryCallSessionParticipantStatsResponse, _$identity);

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

/// @nodoc
abstract mixin class $QueryCallSessionParticipantStatsResponseCopyWith<$Res> {
  factory $QueryCallSessionParticipantStatsResponseCopyWith(
    QueryCallSessionParticipantStatsResponse value,
    $Res Function(QueryCallSessionParticipantStatsResponse) _then,
  ) = _$QueryCallSessionParticipantStatsResponseCopyWithImpl;
  @useResult
  $Res call({
    DateTime? callEndedAt,
    List<CallLevelEventPayload>? callEvents,
    String callId,
    String callSessionId,
    DateTime? callStartedAt,
    String callType,
    CallStatsParticipantCounts counts,
    String duration,
    String? next,
    List<CallStatsParticipant> participants,
    String? prev,
    String? tmpDataSource,
  });
}

/// @nodoc
class _$QueryCallSessionParticipantStatsResponseCopyWithImpl<$Res>
    implements $QueryCallSessionParticipantStatsResponseCopyWith<$Res> {
  _$QueryCallSessionParticipantStatsResponseCopyWithImpl(
    this._self,
    this._then,
  );

  final QueryCallSessionParticipantStatsResponse _self;
  final $Res Function(QueryCallSessionParticipantStatsResponse) _then;

  /// Create a copy of QueryCallSessionParticipantStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callEndedAt = freezed,
    Object? callEvents = freezed,
    Object? callId = null,
    Object? callSessionId = null,
    Object? callStartedAt = freezed,
    Object? callType = null,
    Object? counts = null,
    Object? duration = null,
    Object? next = freezed,
    Object? participants = null,
    Object? prev = freezed,
    Object? tmpDataSource = freezed,
  }) {
    return _then(
      QueryCallSessionParticipantStatsResponse(
        callEndedAt: freezed == callEndedAt
            ? _self.callEndedAt
            : callEndedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        callEvents: freezed == callEvents
            ? _self.callEvents
            : callEvents // ignore: cast_nullable_to_non_nullable
                  as List<CallLevelEventPayload>?,
        callId: null == callId
            ? _self.callId
            : callId // ignore: cast_nullable_to_non_nullable
                  as String,
        callSessionId: null == callSessionId
            ? _self.callSessionId
            : callSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        callStartedAt: freezed == callStartedAt
            ? _self.callStartedAt
            : callStartedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        callType: null == callType
            ? _self.callType
            : callType // ignore: cast_nullable_to_non_nullable
                  as String,
        counts: null == counts
            ? _self.counts
            : counts // ignore: cast_nullable_to_non_nullable
                  as CallStatsParticipantCounts,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        next: freezed == next
            ? _self.next
            : next // ignore: cast_nullable_to_non_nullable
                  as String?,
        participants: null == participants
            ? _self.participants
            : participants // ignore: cast_nullable_to_non_nullable
                  as List<CallStatsParticipant>,
        prev: freezed == prev
            ? _self.prev
            : prev // ignore: cast_nullable_to_non_nullable
                  as String?,
        tmpDataSource: freezed == tmpDataSource
            ? _self.tmpDataSource
            : tmpDataSource // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
