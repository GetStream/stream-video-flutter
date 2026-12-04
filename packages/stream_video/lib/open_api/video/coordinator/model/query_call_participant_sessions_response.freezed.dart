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
  /// Create a copy of QueryCallParticipantSessionsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryCallParticipantSessionsResponseCopyWith<
    QueryCallParticipantSessionsResponse
  >
  get copyWith =>
      _$QueryCallParticipantSessionsResponseCopyWithImpl<
        QueryCallParticipantSessionsResponse
      >(this as QueryCallParticipantSessionsResponse, _$identity);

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

/// @nodoc
abstract mixin class $QueryCallParticipantSessionsResponseCopyWith<$Res> {
  factory $QueryCallParticipantSessionsResponseCopyWith(
    QueryCallParticipantSessionsResponse value,
    $Res Function(QueryCallParticipantSessionsResponse) _then,
  ) = _$QueryCallParticipantSessionsResponseCopyWithImpl;
  @useResult
  $Res call({
    String callId,
    String callSessionId,
    String callType,
    int duration,
    String? next,
    List<ParticipantSessionDetails> participantsSessions,
    String? prev,
    CallSessionResponse? session,
    int totalParticipantDuration,
    int totalParticipantSessions,
  });
}

/// @nodoc
class _$QueryCallParticipantSessionsResponseCopyWithImpl<$Res>
    implements $QueryCallParticipantSessionsResponseCopyWith<$Res> {
  _$QueryCallParticipantSessionsResponseCopyWithImpl(this._self, this._then);

  final QueryCallParticipantSessionsResponse _self;
  final $Res Function(QueryCallParticipantSessionsResponse) _then;

  /// Create a copy of QueryCallParticipantSessionsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callId = null,
    Object? callSessionId = null,
    Object? callType = null,
    Object? duration = null,
    Object? next = freezed,
    Object? participantsSessions = null,
    Object? prev = freezed,
    Object? session = freezed,
    Object? totalParticipantDuration = null,
    Object? totalParticipantSessions = null,
  }) {
    return _then(
      QueryCallParticipantSessionsResponse(
        callId: null == callId
            ? _self.callId
            : callId // ignore: cast_nullable_to_non_nullable
                  as String,
        callSessionId: null == callSessionId
            ? _self.callSessionId
            : callSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        callType: null == callType
            ? _self.callType
            : callType // ignore: cast_nullable_to_non_nullable
                  as String,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as int,
        next: freezed == next
            ? _self.next
            : next // ignore: cast_nullable_to_non_nullable
                  as String?,
        participantsSessions: null == participantsSessions
            ? _self.participantsSessions
            : participantsSessions // ignore: cast_nullable_to_non_nullable
                  as List<ParticipantSessionDetails>,
        prev: freezed == prev
            ? _self.prev
            : prev // ignore: cast_nullable_to_non_nullable
                  as String?,
        session: freezed == session
            ? _self.session
            : session // ignore: cast_nullable_to_non_nullable
                  as CallSessionResponse?,
        totalParticipantDuration: null == totalParticipantDuration
            ? _self.totalParticipantDuration
            : totalParticipantDuration // ignore: cast_nullable_to_non_nullable
                  as int,
        totalParticipantSessions: null == totalParticipantSessions
            ? _self.totalParticipantSessions
            : totalParticipantSessions // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
