// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_call_participant_session_metrics_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetCallParticipantSessionMetricsResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as GetCallParticipantSessionMetricsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetCallParticipantSessionMetricsResponse &&
            (identical(other.client, _this.client) ||
                other.client == _this.client) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.isPublisher, _this.isPublisher) ||
                other.isPublisher == _this.isPublisher) &&
            (identical(other.isSubscriber, _this.isSubscriber) ||
                other.isSubscriber == _this.isSubscriber) &&
            (identical(other.joinedAt, _this.joinedAt) ||
                other.joinedAt == _this.joinedAt) &&
            const DeepCollectionEquality().equals(
              other.publishedTracks,
              _this.publishedTracks,
            ) &&
            (identical(other.publisherType, _this.publisherType) ||
                other.publisherType == _this.publisherType) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as GetCallParticipantSessionMetricsResponse;
    return Object.hash(
      runtimeType,
      _this.client,
      _this.duration,
      _this.isPublisher,
      _this.isSubscriber,
      _this.joinedAt,
      const DeepCollectionEquality().hash(_this.publishedTracks),
      _this.publisherType,
      _this.userId,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as GetCallParticipantSessionMetricsResponse;
    return 'GetCallParticipantSessionMetricsResponse(client: ${_this.client}, duration: ${_this.duration}, isPublisher: ${_this.isPublisher}, isSubscriber: ${_this.isSubscriber}, joinedAt: ${_this.joinedAt}, publishedTracks: ${_this.publishedTracks}, publisherType: ${_this.publisherType}, userId: ${_this.userId}, userSessionId: ${_this.userSessionId})';
  }
}
