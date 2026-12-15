// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_stats_participant.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallStatsParticipant {
  @override
  bool operator ==(Object other) {
    final _this = this as CallStatsParticipant;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallStatsParticipant &&
            (identical(other.latestActivityAt, _this.latestActivityAt) ||
                other.latestActivityAt == _this.latestActivityAt) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            const DeepCollectionEquality().equals(other.roles, _this.roles) &&
            const DeepCollectionEquality().equals(
              other.sessions,
              _this.sessions,
            ) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as CallStatsParticipant;
    return Object.hash(
      runtimeType,
      _this.latestActivityAt,
      _this.name,
      const DeepCollectionEquality().hash(_this.roles),
      const DeepCollectionEquality().hash(_this.sessions),
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as CallStatsParticipant;
    return 'CallStatsParticipant(latestActivityAt: ${_this.latestActivityAt}, name: ${_this.name}, roles: ${_this.roles}, sessions: ${_this.sessions}, userId: ${_this.userId})';
  }
}
