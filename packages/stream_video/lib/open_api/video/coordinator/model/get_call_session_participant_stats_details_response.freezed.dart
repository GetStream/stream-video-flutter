// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_call_session_participant_stats_details_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetCallSessionParticipantStatsDetailsResponse {
  /// Create a copy of GetCallSessionParticipantStatsDetailsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GetCallSessionParticipantStatsDetailsResponseCopyWith<
    GetCallSessionParticipantStatsDetailsResponse
  >
  get copyWith =>
      _$GetCallSessionParticipantStatsDetailsResponseCopyWithImpl<
        GetCallSessionParticipantStatsDetailsResponse
      >(this as GetCallSessionParticipantStatsDetailsResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as GetCallSessionParticipantStatsDetailsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetCallSessionParticipantStatsDetailsResponse &&
            (identical(other.callId, _this.callId) ||
                other.callId == _this.callId) &&
            (identical(other.callSessionId, _this.callSessionId) ||
                other.callSessionId == _this.callSessionId) &&
            (identical(other.callType, _this.callType) ||
                other.callType == _this.callType) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.publisher, _this.publisher) ||
                other.publisher == _this.publisher) &&
            (identical(other.subscriber, _this.subscriber) ||
                other.subscriber == _this.subscriber) &&
            (identical(other.timeframe, _this.timeframe) ||
                other.timeframe == _this.timeframe) &&
            (identical(other.user, _this.user) || other.user == _this.user) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as GetCallSessionParticipantStatsDetailsResponse;
    return Object.hash(
      runtimeType,
      _this.callId,
      _this.callSessionId,
      _this.callType,
      _this.duration,
      _this.publisher,
      _this.subscriber,
      _this.timeframe,
      _this.user,
      _this.userId,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as GetCallSessionParticipantStatsDetailsResponse;
    return 'GetCallSessionParticipantStatsDetailsResponse(callId: ${_this.callId}, callSessionId: ${_this.callSessionId}, callType: ${_this.callType}, duration: ${_this.duration}, publisher: ${_this.publisher}, subscriber: ${_this.subscriber}, timeframe: ${_this.timeframe}, user: ${_this.user}, userId: ${_this.userId}, userSessionId: ${_this.userSessionId})';
  }
}

/// @nodoc
abstract mixin class $GetCallSessionParticipantStatsDetailsResponseCopyWith<
  $Res
> {
  factory $GetCallSessionParticipantStatsDetailsResponseCopyWith(
    GetCallSessionParticipantStatsDetailsResponse value,
    $Res Function(GetCallSessionParticipantStatsDetailsResponse) _then,
  ) = _$GetCallSessionParticipantStatsDetailsResponseCopyWithImpl;
  @useResult
  $Res call({
    String callId,
    String callSessionId,
    String callType,
    String duration,
    ParticipantSeriesPublisherStats? publisher,
    ParticipantSeriesSubscriberStats? subscriber,
    ParticipantSeriesTimeframe? timeframe,
    ParticipantSeriesUserStats? user,
    String userId,
    String userSessionId,
  });
}

/// @nodoc
class _$GetCallSessionParticipantStatsDetailsResponseCopyWithImpl<$Res>
    implements $GetCallSessionParticipantStatsDetailsResponseCopyWith<$Res> {
  _$GetCallSessionParticipantStatsDetailsResponseCopyWithImpl(
    this._self,
    this._then,
  );

  final GetCallSessionParticipantStatsDetailsResponse _self;
  final $Res Function(GetCallSessionParticipantStatsDetailsResponse) _then;

  /// Create a copy of GetCallSessionParticipantStatsDetailsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callId = null,
    Object? callSessionId = null,
    Object? callType = null,
    Object? duration = null,
    Object? publisher = freezed,
    Object? subscriber = freezed,
    Object? timeframe = freezed,
    Object? user = freezed,
    Object? userId = null,
    Object? userSessionId = null,
  }) {
    return _then(
      GetCallSessionParticipantStatsDetailsResponse(
        callId: null == callId
            ? _self.callId
            : callId // ignore: cast_nullable_to_non_nullable
                  as String,
        callSessionId: null == callSessionId
            ? _self.callSessionId
            : callSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        callType: null == callType
            ? _self.callType
            : callType // ignore: cast_nullable_to_non_nullable
                  as String,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        publisher: freezed == publisher
            ? _self.publisher
            : publisher // ignore: cast_nullable_to_non_nullable
                  as ParticipantSeriesPublisherStats?,
        subscriber: freezed == subscriber
            ? _self.subscriber
            : subscriber // ignore: cast_nullable_to_non_nullable
                  as ParticipantSeriesSubscriberStats?,
        timeframe: freezed == timeframe
            ? _self.timeframe
            : timeframe // ignore: cast_nullable_to_non_nullable
                  as ParticipantSeriesTimeframe?,
        user: freezed == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as ParticipantSeriesUserStats?,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
        userSessionId: null == userSessionId
            ? _self.userSessionId
            : userSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
