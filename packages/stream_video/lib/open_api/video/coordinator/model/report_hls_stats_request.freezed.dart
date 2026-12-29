// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_hls_stats_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReportHLSStatsRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as ReportHLSStatsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReportHLSStatsRequest &&
            (identical(other.browser, _this.browser) ||
                other.browser == _this.browser) &&
            (identical(other.browserVersion, _this.browserVersion) ||
                other.browserVersion == _this.browserVersion) &&
            (identical(other.callSessionId, _this.callSessionId) ||
                other.callSessionId == _this.callSessionId) &&
            (identical(other.endReason, _this.endReason) ||
                other.endReason == _this.endReason) &&
            (identical(other.errorCode, _this.errorCode) ||
                other.errorCode == _this.errorCode) &&
            const DeepCollectionEquality().equals(other.events, _this.events) &&
            (identical(other.os, _this.os) || other.os == _this.os) &&
            (identical(other.osVersion, _this.osVersion) ||
                other.osVersion == _this.osVersion) &&
            (identical(other.sdk, _this.sdk) || other.sdk == _this.sdk) &&
            (identical(other.sdkVersion, _this.sdkVersion) ||
                other.sdkVersion == _this.sdkVersion) &&
            (identical(other.stats, _this.stats) ||
                other.stats == _this.stats) &&
            (identical(other.statsToken, _this.statsToken) ||
                other.statsToken == _this.statsToken) &&
            (identical(other.timestamp, _this.timestamp) ||
                other.timestamp == _this.timestamp) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.unifiedSessionId, _this.unifiedSessionId) ||
                other.unifiedSessionId == _this.unifiedSessionId) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as ReportHLSStatsRequest;
    return Object.hash(
      runtimeType,
      _this.browser,
      _this.browserVersion,
      _this.callSessionId,
      _this.endReason,
      _this.errorCode,
      const DeepCollectionEquality().hash(_this.events),
      _this.os,
      _this.osVersion,
      _this.sdk,
      _this.sdkVersion,
      _this.stats,
      _this.statsToken,
      _this.timestamp,
      _this.type,
      _this.unifiedSessionId,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as ReportHLSStatsRequest;
    return 'ReportHLSStatsRequest(browser: ${_this.browser}, browserVersion: ${_this.browserVersion}, callSessionId: ${_this.callSessionId}, endReason: ${_this.endReason}, errorCode: ${_this.errorCode}, events: ${_this.events}, os: ${_this.os}, osVersion: ${_this.osVersion}, sdk: ${_this.sdk}, sdkVersion: ${_this.sdkVersion}, stats: ${_this.stats}, statsToken: ${_this.statsToken}, timestamp: ${_this.timestamp}, type: ${_this.type}, unifiedSessionId: ${_this.unifiedSessionId}, userSessionId: ${_this.userSessionId})';
  }
}
