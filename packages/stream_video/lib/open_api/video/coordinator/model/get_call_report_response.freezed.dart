// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_call_report_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetCallReportResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as GetCallReportResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetCallReportResponse &&
            (identical(other.chatActivity, _this.chatActivity) ||
                other.chatActivity == _this.chatActivity) &&
            (identical(other.digest, _this.digest) ||
                other.digest == _this.digest) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.report, _this.report) ||
                other.report == _this.report) &&
            (identical(other.session, _this.session) ||
                other.session == _this.session) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            const DeepCollectionEquality().equals(
              other.videoReactions,
              _this.videoReactions,
            ));
  }

  @override
  int get hashCode {
    final _this = this as GetCallReportResponse;
    return Object.hash(
      runtimeType,
      _this.chatActivity,
      _this.digest,
      _this.duration,
      _this.report,
      _this.session,
      _this.sessionId,
      const DeepCollectionEquality().hash(_this.videoReactions),
    );
  }

  @override
  String toString() {
    final _this = this as GetCallReportResponse;
    return 'GetCallReportResponse(chatActivity: ${_this.chatActivity}, digest: ${_this.digest}, duration: ${_this.duration}, report: ${_this.report}, session: ${_this.session}, sessionId: ${_this.sessionId}, videoReactions: ${_this.videoReactions})';
  }
}
