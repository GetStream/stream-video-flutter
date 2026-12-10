// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'source_health.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SourceHealth {
  @override
  bool operator ==(Object other) {
    final _this = this as SourceHealth;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SourceHealth &&
            (identical(other.coHostPeak, _this.coHostPeak) ||
                other.coHostPeak == _this.coHostPeak) &&
            (identical(other.deadAirS, _this.deadAirS) ||
                other.deadAirS == _this.deadAirS) &&
            const DeepCollectionEquality().equals(
              other.interruptions,
              _this.interruptions,
            ) &&
            const DeepCollectionEquality().equals(
              other.publisherSessions,
              _this.publisherSessions,
            ));
  }

  @override
  int get hashCode {
    final _this = this as SourceHealth;
    return Object.hash(
      runtimeType,
      _this.coHostPeak,
      _this.deadAirS,
      const DeepCollectionEquality().hash(_this.interruptions),
      const DeepCollectionEquality().hash(_this.publisherSessions),
    );
  }

  @override
  String toString() {
    final _this = this as SourceHealth;
    return 'SourceHealth(coHostPeak: ${_this.coHostPeak}, deadAirS: ${_this.deadAirS}, interruptions: ${_this.interruptions}, publisherSessions: ${_this.publisherSessions})';
  }
}
