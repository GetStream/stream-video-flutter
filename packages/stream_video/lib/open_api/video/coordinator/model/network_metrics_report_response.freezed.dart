// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'network_metrics_report_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NetworkMetricsReportResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as NetworkMetricsReportResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NetworkMetricsReportResponse &&
            (identical(
                  other.averageConnectionTime,
                  _this.averageConnectionTime,
                ) ||
                other.averageConnectionTime == _this.averageConnectionTime) &&
            (identical(other.averageJitter, _this.averageJitter) ||
                other.averageJitter == _this.averageJitter) &&
            (identical(other.averageLatency, _this.averageLatency) ||
                other.averageLatency == _this.averageLatency) &&
            (identical(
                  other.averageTimeToReconnect,
                  _this.averageTimeToReconnect,
                ) ||
                other.averageTimeToReconnect == _this.averageTimeToReconnect));
  }

  @override
  int get hashCode {
    final _this = this as NetworkMetricsReportResponse;
    return Object.hash(
      runtimeType,
      _this.averageConnectionTime,
      _this.averageJitter,
      _this.averageLatency,
      _this.averageTimeToReconnect,
    );
  }

  @override
  String toString() {
    final _this = this as NetworkMetricsReportResponse;
    return 'NetworkMetricsReportResponse(averageConnectionTime: ${_this.averageConnectionTime}, averageJitter: ${_this.averageJitter}, averageLatency: ${_this.averageLatency}, averageTimeToReconnect: ${_this.averageTimeToReconnect})';
  }
}
