// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_stats_session_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallStatsSessionResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as CallStatsSessionResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallStatsSessionResponse &&
            (identical(other.callEndedAt, _this.callEndedAt) ||
                other.callEndedAt == _this.callEndedAt) &&
            (identical(other.callId, _this.callId) ||
                other.callId == _this.callId) &&
            (identical(other.callSessionId, _this.callSessionId) ||
                other.callSessionId == _this.callSessionId) &&
            (identical(other.callStartedAt, _this.callStartedAt) ||
                other.callStartedAt == _this.callStartedAt) &&
            (identical(other.callType, _this.callType) ||
                other.callType == _this.callType) &&
            (identical(other.counts, _this.counts) ||
                other.counts == _this.counts) &&
            (identical(other.generatedAt, _this.generatedAt) ||
                other.generatedAt == _this.generatedAt));
  }

  @override
  int get hashCode {
    final _this = this as CallStatsSessionResponse;
    return Object.hash(
      runtimeType,
      _this.callEndedAt,
      _this.callId,
      _this.callSessionId,
      _this.callStartedAt,
      _this.callType,
      _this.counts,
      _this.generatedAt,
    );
  }

  @override
  String toString() {
    final _this = this as CallStatsSessionResponse;
    return 'CallStatsSessionResponse(callEndedAt: ${_this.callEndedAt}, callId: ${_this.callId}, callSessionId: ${_this.callSessionId}, callStartedAt: ${_this.callStartedAt}, callType: ${_this.callType}, counts: ${_this.counts}, generatedAt: ${_this.generatedAt})';
  }
}
