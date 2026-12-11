// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_participant_timeline.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallParticipantTimeline {
  @override
  bool operator ==(Object other) {
    final _this = this as CallParticipantTimeline;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallParticipantTimeline &&
            const DeepCollectionEquality().equals(other.data, _this.data) &&
            (identical(other.severity, _this.severity) ||
                other.severity == _this.severity) &&
            (identical(other.timestamp, _this.timestamp) ||
                other.timestamp == _this.timestamp) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallParticipantTimeline;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.data),
      _this.severity,
      _this.timestamp,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallParticipantTimeline;
    return 'CallParticipantTimeline(data: ${_this.data}, severity: ${_this.severity}, timestamp: ${_this.timestamp}, type: ${_this.type})';
  }
}
