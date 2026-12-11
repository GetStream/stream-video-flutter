// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_call_participants_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryCallParticipantsResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as QueryCallParticipantsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryCallParticipantsResponse &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.membership, _this.membership) ||
                other.membership == _this.membership) &&
            const DeepCollectionEquality().equals(
              other.ownCapabilities,
              _this.ownCapabilities,
            ) &&
            const DeepCollectionEquality().equals(
              other.participants,
              _this.participants,
            ) &&
            (identical(other.totalParticipants, _this.totalParticipants) ||
                other.totalParticipants == _this.totalParticipants));
  }

  @override
  int get hashCode {
    final _this = this as QueryCallParticipantsResponse;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.duration,
      const DeepCollectionEquality().hash(_this.members),
      _this.membership,
      const DeepCollectionEquality().hash(_this.ownCapabilities),
      const DeepCollectionEquality().hash(_this.participants),
      _this.totalParticipants,
    );
  }

  @override
  String toString() {
    final _this = this as QueryCallParticipantsResponse;
    return 'QueryCallParticipantsResponse(call: ${_this.call}, duration: ${_this.duration}, members: ${_this.members}, membership: ${_this.membership}, ownCapabilities: ${_this.ownCapabilities}, participants: ${_this.participants}, totalParticipants: ${_this.totalParticipants})';
  }
}
