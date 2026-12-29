// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stats_options.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StatsOptions {
  @override
  bool operator ==(Object other) {
    final _this = this as StatsOptions;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StatsOptions &&
            (identical(other.enableHlsStats, _this.enableHlsStats) ||
                other.enableHlsStats == _this.enableHlsStats) &&
            (identical(other.enableRtcStats, _this.enableRtcStats) ||
                other.enableRtcStats == _this.enableRtcStats) &&
            (identical(
                  other.reportingHlsIntervalMs,
                  _this.reportingHlsIntervalMs,
                ) ||
                other.reportingHlsIntervalMs == _this.reportingHlsIntervalMs) &&
            (identical(other.reportingIntervalMs, _this.reportingIntervalMs) ||
                other.reportingIntervalMs == _this.reportingIntervalMs));
  }

  @override
  int get hashCode {
    final _this = this as StatsOptions;
    return Object.hash(
      runtimeType,
      _this.enableHlsStats,
      _this.enableRtcStats,
      _this.reportingHlsIntervalMs,
      _this.reportingIntervalMs,
    );
  }

  @override
  String toString() {
    final _this = this as StatsOptions;
    return 'StatsOptions(enableHlsStats: ${_this.enableHlsStats}, enableRtcStats: ${_this.enableRtcStats}, reportingHlsIntervalMs: ${_this.reportingHlsIntervalMs}, reportingIntervalMs: ${_this.reportingIntervalMs})';
  }
}
