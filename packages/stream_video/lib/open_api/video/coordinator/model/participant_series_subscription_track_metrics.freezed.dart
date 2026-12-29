// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participant_series_subscription_track_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParticipantSeriesSubscriptionTrackMetrics {
  @override
  bool operator ==(Object other) {
    final _this = this as ParticipantSeriesSubscriptionTrackMetrics;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ParticipantSeriesSubscriptionTrackMetrics &&
            (identical(other.publisherName, _this.publisherName) ||
                other.publisherName == _this.publisherName) &&
            (identical(other.publisherUserId, _this.publisherUserId) ||
                other.publisherUserId == _this.publisherUserId) &&
            (identical(
                  other.publisherUserSessionId,
                  _this.publisherUserSessionId,
                ) ||
                other.publisherUserSessionId == _this.publisherUserSessionId) &&
            const DeepCollectionEquality().equals(other.tracks, _this.tracks));
  }

  @override
  int get hashCode {
    final _this = this as ParticipantSeriesSubscriptionTrackMetrics;
    return Object.hash(
      runtimeType,
      _this.publisherName,
      _this.publisherUserId,
      _this.publisherUserSessionId,
      const DeepCollectionEquality().hash(_this.tracks),
    );
  }

  @override
  String toString() {
    final _this = this as ParticipantSeriesSubscriptionTrackMetrics;
    return 'ParticipantSeriesSubscriptionTrackMetrics(publisherName: ${_this.publisherName}, publisherUserId: ${_this.publisherUserId}, publisherUserSessionId: ${_this.publisherUserSessionId}, tracks: ${_this.tracks})';
  }
}
