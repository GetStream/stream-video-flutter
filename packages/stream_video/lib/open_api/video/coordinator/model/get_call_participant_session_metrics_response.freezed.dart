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
  /// Create a copy of GetCallParticipantSessionMetricsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GetCallParticipantSessionMetricsResponseCopyWith<
    GetCallParticipantSessionMetricsResponse
  >
  get copyWith =>
      _$GetCallParticipantSessionMetricsResponseCopyWithImpl<
        GetCallParticipantSessionMetricsResponse
      >(this as GetCallParticipantSessionMetricsResponse, _$identity);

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

/// @nodoc
abstract mixin class $GetCallParticipantSessionMetricsResponseCopyWith<$Res> {
  factory $GetCallParticipantSessionMetricsResponseCopyWith(
    GetCallParticipantSessionMetricsResponse value,
    $Res Function(GetCallParticipantSessionMetricsResponse) _then,
  ) = _$GetCallParticipantSessionMetricsResponseCopyWithImpl;
  @useResult
  $Res call({
    SessionClient? client,
    String duration,
    bool? isPublisher,
    bool? isSubscriber,
    DateTime? joinedAt,
    List<PublishedTrackMetrics>? publishedTracks,
    String? publisherType,
    String? userId,
    String? userSessionId,
  });
}

/// @nodoc
class _$GetCallParticipantSessionMetricsResponseCopyWithImpl<$Res>
    implements $GetCallParticipantSessionMetricsResponseCopyWith<$Res> {
  _$GetCallParticipantSessionMetricsResponseCopyWithImpl(
    this._self,
    this._then,
  );

  final GetCallParticipantSessionMetricsResponse _self;
  final $Res Function(GetCallParticipantSessionMetricsResponse) _then;

  /// Create a copy of GetCallParticipantSessionMetricsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? client = freezed,
    Object? duration = null,
    Object? isPublisher = freezed,
    Object? isSubscriber = freezed,
    Object? joinedAt = freezed,
    Object? publishedTracks = freezed,
    Object? publisherType = freezed,
    Object? userId = freezed,
    Object? userSessionId = freezed,
  }) {
    return _then(
      GetCallParticipantSessionMetricsResponse(
        client: freezed == client
            ? _self.client
            : client // ignore: cast_nullable_to_non_nullable
                  as SessionClient?,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        isPublisher: freezed == isPublisher
            ? _self.isPublisher
            : isPublisher // ignore: cast_nullable_to_non_nullable
                  as bool?,
        isSubscriber: freezed == isSubscriber
            ? _self.isSubscriber
            : isSubscriber // ignore: cast_nullable_to_non_nullable
                  as bool?,
        joinedAt: freezed == joinedAt
            ? _self.joinedAt
            : joinedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        publishedTracks: freezed == publishedTracks
            ? _self.publishedTracks
            : publishedTracks // ignore: cast_nullable_to_non_nullable
                  as List<PublishedTrackMetrics>?,
        publisherType: freezed == publisherType
            ? _self.publisherType
            : publisherType // ignore: cast_nullable_to_non_nullable
                  as String?,
        userId: freezed == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String?,
        userSessionId: freezed == userSessionId
            ? _self.userSessionId
            : userSessionId // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
