// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'joins.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Joins {
  @override
  bool operator ==(Object other) {
    final _this = this as Joins;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Joins &&
            const DeepCollectionEquality().equals(
              other.disconnectReasons,
              _this.disconnectReasons,
            ) &&
            const DeepCollectionEquality().equals(
              other.failureStages,
              _this.failureStages,
            ) &&
            (identical(other.joinAttempts, _this.joinAttempts) ||
                other.joinAttempts == _this.joinAttempts) &&
            (identical(other.joinSuccessRate, _this.joinSuccessRate) ||
                other.joinSuccessRate == _this.joinSuccessRate) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason));
  }

  @override
  int get hashCode {
    final _this = this as Joins;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.disconnectReasons),
      const DeepCollectionEquality().hash(_this.failureStages),
      _this.joinAttempts,
      _this.joinSuccessRate,
      _this.reason,
    );
  }

  @override
  String toString() {
    final _this = this as Joins;
    return 'Joins(disconnectReasons: ${_this.disconnectReasons}, failureStages: ${_this.failureStages}, joinAttempts: ${_this.joinAttempts}, joinSuccessRate: ${_this.joinSuccessRate}, reason: ${_this.reason})';
  }
}
