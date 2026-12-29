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
