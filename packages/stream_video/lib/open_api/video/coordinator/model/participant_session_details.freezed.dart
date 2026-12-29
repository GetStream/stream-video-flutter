// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participant_session_details.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParticipantSessionDetails {
  @override
  bool operator ==(Object other) {
    final _this = this as ParticipantSessionDetails;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ParticipantSessionDetails &&
            (identical(other.durationInSeconds, _this.durationInSeconds) ||
                other.durationInSeconds == _this.durationInSeconds) &&
            (identical(other.joinedAt, _this.joinedAt) ||
                other.joinedAt == _this.joinedAt) &&
            (identical(other.leftAt, _this.leftAt) ||
                other.leftAt == _this.leftAt) &&
            (identical(other.publisherType, _this.publisherType) ||
                other.publisherType == _this.publisherType) &&
            const DeepCollectionEquality().equals(other.roles, _this.roles) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as ParticipantSessionDetails;
    return Object.hash(
      runtimeType,
      _this.durationInSeconds,
      _this.joinedAt,
      _this.leftAt,
      _this.publisherType,
      const DeepCollectionEquality().hash(_this.roles),
      _this.userId,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as ParticipantSessionDetails;
    return 'ParticipantSessionDetails(durationInSeconds: ${_this.durationInSeconds}, joinedAt: ${_this.joinedAt}, leftAt: ${_this.leftAt}, publisherType: ${_this.publisherType}, roles: ${_this.roles}, userId: ${_this.userId}, userSessionId: ${_this.userSessionId})';
  }
}
