// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscriber_stats_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SubscriberStatsResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as SubscriberStatsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SubscriberStatsResponse &&
            (identical(other.total, _this.total) ||
                other.total == _this.total) &&
            (identical(
                  other.totalSubscribedDurationSeconds,
                  _this.totalSubscribedDurationSeconds,
                ) ||
                other.totalSubscribedDurationSeconds ==
                    _this.totalSubscribedDurationSeconds) &&
            (identical(other.unique, _this.unique) ||
                other.unique == _this.unique));
  }

  @override
  int get hashCode {
    final _this = this as SubscriberStatsResponse;
    return Object.hash(
      runtimeType,
      _this.total,
      _this.totalSubscribedDurationSeconds,
      _this.unique,
    );
  }

  @override
  String toString() {
    final _this = this as SubscriberStatsResponse;
    return 'SubscriberStatsResponse(total: ${_this.total}, totalSubscribedDurationSeconds: ${_this.totalSubscribedDurationSeconds}, unique: ${_this.unique})';
  }
}
