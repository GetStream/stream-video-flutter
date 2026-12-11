// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'send_call_data_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SendCallDataRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as SendCallDataRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SendCallDataRequest &&
            const DeepCollectionEquality().equals(other.data, _this.data) &&
            (identical(other.seq, _this.seq) || other.seq == _this.seq) &&
            (identical(other.topic, _this.topic) ||
                other.topic == _this.topic) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as SendCallDataRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.data),
      _this.seq,
      _this.topic,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as SendCallDataRequest;
    return 'SendCallDataRequest(data: ${_this.data}, seq: ${_this.seq}, topic: ${_this.topic}, userSessionId: ${_this.userSessionId})';
  }
}
