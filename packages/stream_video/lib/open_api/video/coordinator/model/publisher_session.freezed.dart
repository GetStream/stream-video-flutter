// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'publisher_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PublisherSession {
  /// Create a copy of PublisherSession
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PublisherSessionCopyWith<PublisherSession> get copyWith =>
      _$PublisherSessionCopyWithImpl<PublisherSession>(
        this as PublisherSession,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PublisherSession;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PublisherSession &&
            (identical(other.avgJitterMs, _this.avgJitterMs) ||
                other.avgJitterMs == _this.avgJitterMs) &&
            (identical(other.browser, _this.browser) ||
                other.browser == _this.browser) &&
            (identical(other.deliveryZone, _this.deliveryZone) ||
                other.deliveryZone == _this.deliveryZone) &&
            (identical(other.durationMin, _this.durationMin) ||
                other.durationMin == _this.durationMin) &&
            (identical(other.encoding, _this.encoding) ||
                other.encoding == _this.encoding) &&
            (identical(other.ingest, _this.ingest) ||
                other.ingest == _this.ingest) &&
            (identical(other.os, _this.os) || other.os == _this.os) &&
            (identical(other.sendQualityScore, _this.sendQualityScore) ||
                other.sendQualityScore == _this.sendQualityScore) &&
            (identical(other.startedOffsetMin, _this.startedOffsetMin) ||
                other.startedOffsetMin == _this.startedOffsetMin) &&
            (identical(other.tool, _this.tool) || other.tool == _this.tool) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as PublisherSession;
    return Object.hash(
      runtimeType,
      _this.avgJitterMs,
      _this.browser,
      _this.deliveryZone,
      _this.durationMin,
      _this.encoding,
      _this.ingest,
      _this.os,
      _this.sendQualityScore,
      _this.startedOffsetMin,
      _this.tool,
      _this.userId,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as PublisherSession;
    return 'PublisherSession(avgJitterMs: ${_this.avgJitterMs}, browser: ${_this.browser}, deliveryZone: ${_this.deliveryZone}, durationMin: ${_this.durationMin}, encoding: ${_this.encoding}, ingest: ${_this.ingest}, os: ${_this.os}, sendQualityScore: ${_this.sendQualityScore}, startedOffsetMin: ${_this.startedOffsetMin}, tool: ${_this.tool}, userId: ${_this.userId}, userSessionId: ${_this.userSessionId})';
  }
}

/// @nodoc
abstract mixin class $PublisherSessionCopyWith<$Res> {
  factory $PublisherSessionCopyWith(
    PublisherSession value,
    $Res Function(PublisherSession) _then,
  ) = _$PublisherSessionCopyWithImpl;
  @useResult
  $Res call({
    double? avgJitterMs,
    String? browser,
    String? deliveryZone,
    double durationMin,
    EncodingProfile? encoding,
    String? ingest,
    String? os,
    double? sendQualityScore,
    double startedOffsetMin,
    String? tool,
    String userId,
    String userSessionId,
  });
}

/// @nodoc
class _$PublisherSessionCopyWithImpl<$Res>
    implements $PublisherSessionCopyWith<$Res> {
  _$PublisherSessionCopyWithImpl(this._self, this._then);

  final PublisherSession _self;
  final $Res Function(PublisherSession) _then;

  /// Create a copy of PublisherSession
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? avgJitterMs = freezed,
    Object? browser = freezed,
    Object? deliveryZone = freezed,
    Object? durationMin = null,
    Object? encoding = freezed,
    Object? ingest = freezed,
    Object? os = freezed,
    Object? sendQualityScore = freezed,
    Object? startedOffsetMin = null,
    Object? tool = freezed,
    Object? userId = null,
    Object? userSessionId = null,
  }) {
    return _then(
      PublisherSession(
        avgJitterMs: freezed == avgJitterMs
            ? _self.avgJitterMs
            : avgJitterMs // ignore: cast_nullable_to_non_nullable
                  as double?,
        browser: freezed == browser
            ? _self.browser
            : browser // ignore: cast_nullable_to_non_nullable
                  as String?,
        deliveryZone: freezed == deliveryZone
            ? _self.deliveryZone
            : deliveryZone // ignore: cast_nullable_to_non_nullable
                  as String?,
        durationMin: null == durationMin
            ? _self.durationMin
            : durationMin // ignore: cast_nullable_to_non_nullable
                  as double,
        encoding: freezed == encoding
            ? _self.encoding
            : encoding // ignore: cast_nullable_to_non_nullable
                  as EncodingProfile?,
        ingest: freezed == ingest
            ? _self.ingest
            : ingest // ignore: cast_nullable_to_non_nullable
                  as String?,
        os: freezed == os
            ? _self.os
            : os // ignore: cast_nullable_to_non_nullable
                  as String?,
        sendQualityScore: freezed == sendQualityScore
            ? _self.sendQualityScore
            : sendQualityScore // ignore: cast_nullable_to_non_nullable
                  as double?,
        startedOffsetMin: null == startedOffsetMin
            ? _self.startedOffsetMin
            : startedOffsetMin // ignore: cast_nullable_to_non_nullable
                  as double,
        tool: freezed == tool
            ? _self.tool
            : tool // ignore: cast_nullable_to_non_nullable
                  as String?,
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
