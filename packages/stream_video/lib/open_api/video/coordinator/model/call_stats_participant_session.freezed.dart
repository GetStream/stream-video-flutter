// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_stats_participant_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallStatsParticipantSession {
  /// Create a copy of CallStatsParticipantSession
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallStatsParticipantSessionCopyWith<CallStatsParticipantSession>
  get copyWith =>
      _$CallStatsParticipantSessionCopyWithImpl<CallStatsParticipantSession>(
        this as CallStatsParticipantSession,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallStatsParticipantSession;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallStatsParticipantSession &&
            (identical(other.browser, _this.browser) ||
                other.browser == _this.browser) &&
            (identical(other.browserVersion, _this.browserVersion) ||
                other.browserVersion == _this.browserVersion) &&
            (identical(other.cqScore, _this.cqScore) ||
                other.cqScore == _this.cqScore) &&
            (identical(other.currentIp, _this.currentIp) ||
                other.currentIp == _this.currentIp) &&
            (identical(other.currentSfu, _this.currentSfu) ||
                other.currentSfu == _this.currentSfu) &&
            (identical(
                  other.distanceToSfuKilometers,
                  _this.distanceToSfuKilometers,
                ) ||
                other.distanceToSfuKilometers ==
                    _this.distanceToSfuKilometers) &&
            (identical(other.endedAt, _this.endedAt) ||
                other.endedAt == _this.endedAt) &&
            (identical(other.freezesDurationMs, _this.freezesDurationMs) ||
                other.freezesDurationMs == _this.freezesDurationMs) &&
            (identical(other.ingress, _this.ingress) ||
                other.ingress == _this.ingress) &&
            (identical(other.isLive, _this.isLive) ||
                other.isLive == _this.isLive) &&
            (identical(other.jitterMs, _this.jitterMs) ||
                other.jitterMs == _this.jitterMs) &&
            (identical(other.latencyMs, _this.latencyMs) ||
                other.latencyMs == _this.latencyMs) &&
            (identical(other.location, _this.location) ||
                other.location == _this.location) &&
            (identical(other.os, _this.os) || other.os == _this.os) &&
            (identical(other.publishedTracks, _this.publishedTracks) ||
                other.publishedTracks == _this.publishedTracks) &&
            (identical(other.publisherType, _this.publisherType) ||
                other.publisherType == _this.publisherType) &&
            (identical(other.sdk, _this.sdk) || other.sdk == _this.sdk) &&
            (identical(other.sdkVersion, _this.sdkVersion) ||
                other.sdkVersion == _this.sdkVersion) &&
            (identical(other.startedAt, _this.startedAt) ||
                other.startedAt == _this.startedAt) &&
            (identical(other.unifiedSessionId, _this.unifiedSessionId) ||
                other.unifiedSessionId == _this.unifiedSessionId) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId) &&
            (identical(other.webrtcVersion, _this.webrtcVersion) ||
                other.webrtcVersion == _this.webrtcVersion));
  }

  @override
  int get hashCode {
    final _this = this as CallStatsParticipantSession;
    return Object.hashAll([
      runtimeType,
      _this.browser,
      _this.browserVersion,
      _this.cqScore,
      _this.currentIp,
      _this.currentSfu,
      _this.distanceToSfuKilometers,
      _this.endedAt,
      _this.freezesDurationMs,
      _this.ingress,
      _this.isLive,
      _this.jitterMs,
      _this.latencyMs,
      _this.location,
      _this.os,
      _this.publishedTracks,
      _this.publisherType,
      _this.sdk,
      _this.sdkVersion,
      _this.startedAt,
      _this.unifiedSessionId,
      _this.userSessionId,
      _this.webrtcVersion,
    ]);
  }

  @override
  String toString() {
    final _this = this as CallStatsParticipantSession;
    return 'CallStatsParticipantSession(browser: ${_this.browser}, browserVersion: ${_this.browserVersion}, cqScore: ${_this.cqScore}, currentIp: ${_this.currentIp}, currentSfu: ${_this.currentSfu}, distanceToSfuKilometers: ${_this.distanceToSfuKilometers}, endedAt: ${_this.endedAt}, freezesDurationMs: ${_this.freezesDurationMs}, ingress: ${_this.ingress}, isLive: ${_this.isLive}, jitterMs: ${_this.jitterMs}, latencyMs: ${_this.latencyMs}, location: ${_this.location}, os: ${_this.os}, publishedTracks: ${_this.publishedTracks}, publisherType: ${_this.publisherType}, sdk: ${_this.sdk}, sdkVersion: ${_this.sdkVersion}, startedAt: ${_this.startedAt}, unifiedSessionId: ${_this.unifiedSessionId}, userSessionId: ${_this.userSessionId}, webrtcVersion: ${_this.webrtcVersion})';
  }
}

/// @nodoc
abstract mixin class $CallStatsParticipantSessionCopyWith<$Res> {
  factory $CallStatsParticipantSessionCopyWith(
    CallStatsParticipantSession value,
    $Res Function(CallStatsParticipantSession) _then,
  ) = _$CallStatsParticipantSessionCopyWithImpl;
  @useResult
  $Res call({
    String? browser,
    String? browserVersion,
    int? cqScore,
    String? currentIp,
    String? currentSfu,
    double? distanceToSfuKilometers,
    DateTime? endedAt,
    int? freezesDurationMs,
    String? ingress,
    bool isLive,
    int? jitterMs,
    int? latencyMs,
    CallStatsLocation? location,
    String? os,
    PublishedTrackFlags publishedTracks,
    String? publisherType,
    String? sdk,
    String? sdkVersion,
    DateTime? startedAt,
    String? unifiedSessionId,
    String userSessionId,
    String? webrtcVersion,
  });
}

/// @nodoc
class _$CallStatsParticipantSessionCopyWithImpl<$Res>
    implements $CallStatsParticipantSessionCopyWith<$Res> {
  _$CallStatsParticipantSessionCopyWithImpl(this._self, this._then);

  final CallStatsParticipantSession _self;
  final $Res Function(CallStatsParticipantSession) _then;

  /// Create a copy of CallStatsParticipantSession
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? browser = freezed,
    Object? browserVersion = freezed,
    Object? cqScore = freezed,
    Object? currentIp = freezed,
    Object? currentSfu = freezed,
    Object? distanceToSfuKilometers = freezed,
    Object? endedAt = freezed,
    Object? freezesDurationMs = freezed,
    Object? ingress = freezed,
    Object? isLive = null,
    Object? jitterMs = freezed,
    Object? latencyMs = freezed,
    Object? location = freezed,
    Object? os = freezed,
    Object? publishedTracks = null,
    Object? publisherType = freezed,
    Object? sdk = freezed,
    Object? sdkVersion = freezed,
    Object? startedAt = freezed,
    Object? unifiedSessionId = freezed,
    Object? userSessionId = null,
    Object? webrtcVersion = freezed,
  }) {
    return _then(
      CallStatsParticipantSession(
        browser: freezed == browser
            ? _self.browser
            : browser // ignore: cast_nullable_to_non_nullable
                  as String?,
        browserVersion: freezed == browserVersion
            ? _self.browserVersion
            : browserVersion // ignore: cast_nullable_to_non_nullable
                  as String?,
        cqScore: freezed == cqScore
            ? _self.cqScore
            : cqScore // ignore: cast_nullable_to_non_nullable
                  as int?,
        currentIp: freezed == currentIp
            ? _self.currentIp
            : currentIp // ignore: cast_nullable_to_non_nullable
                  as String?,
        currentSfu: freezed == currentSfu
            ? _self.currentSfu
            : currentSfu // ignore: cast_nullable_to_non_nullable
                  as String?,
        distanceToSfuKilometers: freezed == distanceToSfuKilometers
            ? _self.distanceToSfuKilometers
            : distanceToSfuKilometers // ignore: cast_nullable_to_non_nullable
                  as double?,
        endedAt: freezed == endedAt
            ? _self.endedAt
            : endedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        freezesDurationMs: freezed == freezesDurationMs
            ? _self.freezesDurationMs
            : freezesDurationMs // ignore: cast_nullable_to_non_nullable
                  as int?,
        ingress: freezed == ingress
            ? _self.ingress
            : ingress // ignore: cast_nullable_to_non_nullable
                  as String?,
        isLive: null == isLive
            ? _self.isLive
            : isLive // ignore: cast_nullable_to_non_nullable
                  as bool,
        jitterMs: freezed == jitterMs
            ? _self.jitterMs
            : jitterMs // ignore: cast_nullable_to_non_nullable
                  as int?,
        latencyMs: freezed == latencyMs
            ? _self.latencyMs
            : latencyMs // ignore: cast_nullable_to_non_nullable
                  as int?,
        location: freezed == location
            ? _self.location
            : location // ignore: cast_nullable_to_non_nullable
                  as CallStatsLocation?,
        os: freezed == os
            ? _self.os
            : os // ignore: cast_nullable_to_non_nullable
                  as String?,
        publishedTracks: null == publishedTracks
            ? _self.publishedTracks
            : publishedTracks // ignore: cast_nullable_to_non_nullable
                  as PublishedTrackFlags,
        publisherType: freezed == publisherType
            ? _self.publisherType
            : publisherType // ignore: cast_nullable_to_non_nullable
                  as String?,
        sdk: freezed == sdk
            ? _self.sdk
            : sdk // ignore: cast_nullable_to_non_nullable
                  as String?,
        sdkVersion: freezed == sdkVersion
            ? _self.sdkVersion
            : sdkVersion // ignore: cast_nullable_to_non_nullable
                  as String?,
        startedAt: freezed == startedAt
            ? _self.startedAt
            : startedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        unifiedSessionId: freezed == unifiedSessionId
            ? _self.unifiedSessionId
            : unifiedSessionId // ignore: cast_nullable_to_non_nullable
                  as String?,
        userSessionId: null == userSessionId
            ? _self.userSessionId
            : userSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        webrtcVersion: freezed == webrtcVersion
            ? _self.webrtcVersion
            : webrtcVersion // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
