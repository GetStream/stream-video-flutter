// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'collect_user_feedback_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CollectUserFeedbackRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as CollectUserFeedbackRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CollectUserFeedbackRequest &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.rating, _this.rating) ||
                other.rating == _this.rating) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.sdk, _this.sdk) || other.sdk == _this.sdk) &&
            (identical(other.sdkVersion, _this.sdkVersion) ||
                other.sdkVersion == _this.sdkVersion) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as CollectUserFeedbackRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.custom),
      _this.rating,
      _this.reason,
      _this.sdk,
      _this.sdkVersion,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as CollectUserFeedbackRequest;
    return 'CollectUserFeedbackRequest(custom: ${_this.custom}, rating: ${_this.rating}, reason: ${_this.reason}, sdk: ${_this.sdk}, sdkVersion: ${_this.sdkVersion}, userSessionId: ${_this.userSessionId})';
  }
}
