// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_call_stats_map_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryCallStatsMapResponse {
  /// Create a copy of QueryCallStatsMapResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryCallStatsMapResponseCopyWith<QueryCallStatsMapResponse> get copyWith =>
      _$QueryCallStatsMapResponseCopyWithImpl<QueryCallStatsMapResponse>(
        this as QueryCallStatsMapResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as QueryCallStatsMapResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryCallStatsMapResponse &&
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
            (identical(other.dataSource, _this.dataSource) ||
                other.dataSource == _this.dataSource) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.endTime, _this.endTime) ||
                other.endTime == _this.endTime) &&
            (identical(other.generatedAt, _this.generatedAt) ||
                other.generatedAt == _this.generatedAt) &&
            (identical(other.publishers, _this.publishers) ||
                other.publishers == _this.publishers) &&
            (identical(other.sfus, _this.sfus) || other.sfus == _this.sfus) &&
            (identical(other.startTime, _this.startTime) ||
                other.startTime == _this.startTime) &&
            (identical(other.subscribers, _this.subscribers) ||
                other.subscribers == _this.subscribers));
  }

  @override
  int get hashCode {
    final _this = this as QueryCallStatsMapResponse;
    return Object.hash(
      runtimeType,
      _this.callEndedAt,
      _this.callId,
      _this.callSessionId,
      _this.callStartedAt,
      _this.callType,
      _this.counts,
      _this.dataSource,
      _this.duration,
      _this.endTime,
      _this.generatedAt,
      _this.publishers,
      _this.sfus,
      _this.startTime,
      _this.subscribers,
    );
  }

  @override
  String toString() {
    final _this = this as QueryCallStatsMapResponse;
    return 'QueryCallStatsMapResponse(callEndedAt: ${_this.callEndedAt}, callId: ${_this.callId}, callSessionId: ${_this.callSessionId}, callStartedAt: ${_this.callStartedAt}, callType: ${_this.callType}, counts: ${_this.counts}, dataSource: ${_this.dataSource}, duration: ${_this.duration}, endTime: ${_this.endTime}, generatedAt: ${_this.generatedAt}, publishers: ${_this.publishers}, sfus: ${_this.sfus}, startTime: ${_this.startTime}, subscribers: ${_this.subscribers})';
  }
}

/// @nodoc
abstract mixin class $QueryCallStatsMapResponseCopyWith<$Res> {
  factory $QueryCallStatsMapResponseCopyWith(
    QueryCallStatsMapResponse value,
    $Res Function(QueryCallStatsMapResponse) _then,
  ) = _$QueryCallStatsMapResponseCopyWithImpl;
  @useResult
  $Res call({
    DateTime? callEndedAt,
    String callId,
    String callSessionId,
    DateTime? callStartedAt,
    String callType,
    CallStatsParticipantCounts counts,
    String? dataSource,
    String duration,
    DateTime? endTime,
    DateTime? generatedAt,
    CallStatsMapPublishers? publishers,
    CallStatsMapSFUs? sfus,
    DateTime? startTime,
    CallStatsMapSubscribers? subscribers,
  });
}

/// @nodoc
class _$QueryCallStatsMapResponseCopyWithImpl<$Res>
    implements $QueryCallStatsMapResponseCopyWith<$Res> {
  _$QueryCallStatsMapResponseCopyWithImpl(this._self, this._then);

  final QueryCallStatsMapResponse _self;
  final $Res Function(QueryCallStatsMapResponse) _then;

  /// Create a copy of QueryCallStatsMapResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callEndedAt = freezed,
    Object? callId = null,
    Object? callSessionId = null,
    Object? callStartedAt = freezed,
    Object? callType = null,
    Object? counts = null,
    Object? dataSource = freezed,
    Object? duration = null,
    Object? endTime = freezed,
    Object? generatedAt = freezed,
    Object? publishers = freezed,
    Object? sfus = freezed,
    Object? startTime = freezed,
    Object? subscribers = freezed,
  }) {
    return _then(
      QueryCallStatsMapResponse(
        callEndedAt: freezed == callEndedAt
            ? _self.callEndedAt
            : callEndedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        callId: null == callId
            ? _self.callId
            : callId // ignore: cast_nullable_to_non_nullable
                  as String,
        callSessionId: null == callSessionId
            ? _self.callSessionId
            : callSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        callStartedAt: freezed == callStartedAt
            ? _self.callStartedAt
            : callStartedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        callType: null == callType
            ? _self.callType
            : callType // ignore: cast_nullable_to_non_nullable
                  as String,
        counts: null == counts
            ? _self.counts
            : counts // ignore: cast_nullable_to_non_nullable
                  as CallStatsParticipantCounts,
        dataSource: freezed == dataSource
            ? _self.dataSource
            : dataSource // ignore: cast_nullable_to_non_nullable
                  as String?,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        endTime: freezed == endTime
            ? _self.endTime
            : endTime // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        generatedAt: freezed == generatedAt
            ? _self.generatedAt
            : generatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        publishers: freezed == publishers
            ? _self.publishers
            : publishers // ignore: cast_nullable_to_non_nullable
                  as CallStatsMapPublishers?,
        sfus: freezed == sfus
            ? _self.sfus
            : sfus // ignore: cast_nullable_to_non_nullable
                  as CallStatsMapSFUs?,
        startTime: freezed == startTime
            ? _self.startTime
            : startTime // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        subscribers: freezed == subscribers
            ? _self.subscribers
            : subscribers // ignore: cast_nullable_to_non_nullable
                  as CallStatsMapSubscribers?,
      ),
    );
  }
}
