// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_session_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallSessionResponse {
  /// Create a copy of CallSessionResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallSessionResponseCopyWith<CallSessionResponse> get copyWith =>
      _$CallSessionResponseCopyWithImpl<CallSessionResponse>(
        this as CallSessionResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallSessionResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallSessionResponse &&
            const DeepCollectionEquality().equals(
              other.acceptedBy,
              _this.acceptedBy,
            ) &&
            (identical(
                  other.anonymousParticipantCount,
                  _this.anonymousParticipantCount,
                ) ||
                other.anonymousParticipantCount ==
                    _this.anonymousParticipantCount) &&
            (identical(other.endedAt, _this.endedAt) ||
                other.endedAt == _this.endedAt) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.liveEndedAt, _this.liveEndedAt) ||
                other.liveEndedAt == _this.liveEndedAt) &&
            (identical(other.liveStartedAt, _this.liveStartedAt) ||
                other.liveStartedAt == _this.liveStartedAt) &&
            const DeepCollectionEquality().equals(
              other.missedBy,
              _this.missedBy,
            ) &&
            const DeepCollectionEquality().equals(
              other.participants,
              _this.participants,
            ) &&
            const DeepCollectionEquality().equals(
              other.participantsCountByRole,
              _this.participantsCountByRole,
            ) &&
            const DeepCollectionEquality().equals(
              other.rejectedBy,
              _this.rejectedBy,
            ) &&
            (identical(other.startedAt, _this.startedAt) ||
                other.startedAt == _this.startedAt) &&
            (identical(other.timerEndsAt, _this.timerEndsAt) ||
                other.timerEndsAt == _this.timerEndsAt));
  }

  @override
  int get hashCode {
    final _this = this as CallSessionResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.acceptedBy),
      _this.anonymousParticipantCount,
      _this.endedAt,
      _this.id,
      _this.liveEndedAt,
      _this.liveStartedAt,
      const DeepCollectionEquality().hash(_this.missedBy),
      const DeepCollectionEquality().hash(_this.participants),
      const DeepCollectionEquality().hash(_this.participantsCountByRole),
      const DeepCollectionEquality().hash(_this.rejectedBy),
      _this.startedAt,
      _this.timerEndsAt,
    );
  }

  @override
  String toString() {
    final _this = this as CallSessionResponse;
    return 'CallSessionResponse(acceptedBy: ${_this.acceptedBy}, anonymousParticipantCount: ${_this.anonymousParticipantCount}, endedAt: ${_this.endedAt}, id: ${_this.id}, liveEndedAt: ${_this.liveEndedAt}, liveStartedAt: ${_this.liveStartedAt}, missedBy: ${_this.missedBy}, participants: ${_this.participants}, participantsCountByRole: ${_this.participantsCountByRole}, rejectedBy: ${_this.rejectedBy}, startedAt: ${_this.startedAt}, timerEndsAt: ${_this.timerEndsAt})';
  }
}

/// @nodoc
abstract mixin class $CallSessionResponseCopyWith<$Res> {
  factory $CallSessionResponseCopyWith(
    CallSessionResponse value,
    $Res Function(CallSessionResponse) _then,
  ) = _$CallSessionResponseCopyWithImpl;
  @useResult
  $Res call({
    Map<String, DateTime> acceptedBy,
    int anonymousParticipantCount,
    DateTime? endedAt,
    String id,
    DateTime? liveEndedAt,
    DateTime? liveStartedAt,
    Map<String, DateTime> missedBy,
    List<CallParticipantResponse> participants,
    Map<String, int> participantsCountByRole,
    Map<String, DateTime> rejectedBy,
    DateTime? startedAt,
    DateTime? timerEndsAt,
  });
}

/// @nodoc
class _$CallSessionResponseCopyWithImpl<$Res>
    implements $CallSessionResponseCopyWith<$Res> {
  _$CallSessionResponseCopyWithImpl(this._self, this._then);

  final CallSessionResponse _self;
  final $Res Function(CallSessionResponse) _then;

  /// Create a copy of CallSessionResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? acceptedBy = null,
    Object? anonymousParticipantCount = null,
    Object? endedAt = freezed,
    Object? id = null,
    Object? liveEndedAt = freezed,
    Object? liveStartedAt = freezed,
    Object? missedBy = null,
    Object? participants = null,
    Object? participantsCountByRole = null,
    Object? rejectedBy = null,
    Object? startedAt = freezed,
    Object? timerEndsAt = freezed,
  }) {
    return _then(
      CallSessionResponse(
        acceptedBy: null == acceptedBy
            ? _self.acceptedBy
            : acceptedBy // ignore: cast_nullable_to_non_nullable
                  as Map<String, DateTime>,
        anonymousParticipantCount: null == anonymousParticipantCount
            ? _self.anonymousParticipantCount
            : anonymousParticipantCount // ignore: cast_nullable_to_non_nullable
                  as int,
        endedAt: freezed == endedAt
            ? _self.endedAt
            : endedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        liveEndedAt: freezed == liveEndedAt
            ? _self.liveEndedAt
            : liveEndedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        liveStartedAt: freezed == liveStartedAt
            ? _self.liveStartedAt
            : liveStartedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        missedBy: null == missedBy
            ? _self.missedBy
            : missedBy // ignore: cast_nullable_to_non_nullable
                  as Map<String, DateTime>,
        participants: null == participants
            ? _self.participants
            : participants // ignore: cast_nullable_to_non_nullable
                  as List<CallParticipantResponse>,
        participantsCountByRole: null == participantsCountByRole
            ? _self.participantsCountByRole
            : participantsCountByRole // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        rejectedBy: null == rejectedBy
            ? _self.rejectedBy
            : rejectedBy // ignore: cast_nullable_to_non_nullable
                  as Map<String, DateTime>,
        startedAt: freezed == startedAt
            ? _self.startedAt
            : startedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        timerEndsAt: freezed == timerEndsAt
            ? _self.timerEndsAt
            : timerEndsAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}
