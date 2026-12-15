// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_warning_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SessionWarningResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as SessionWarningResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SessionWarningResponse &&
            (identical(other.code, _this.code) || other.code == _this.code) &&
            (identical(other.time, _this.time) || other.time == _this.time) &&
            (identical(other.warning, _this.warning) ||
                other.warning == _this.warning));
  }

  @override
  int get hashCode {
    final _this = this as SessionWarningResponse;
    return Object.hash(runtimeType, _this.code, _this.time, _this.warning);
  }

  @override
  String toString() {
    final _this = this as SessionWarningResponse;
    return 'SessionWarningResponse(code: ${_this.code}, time: ${_this.time}, warning: ${_this.warning})';
  }
}
