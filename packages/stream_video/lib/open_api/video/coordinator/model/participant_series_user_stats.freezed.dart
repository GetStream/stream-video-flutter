// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participant_series_user_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParticipantSeriesUserStats {
  @override
  bool operator ==(Object other) {
    final _this = this as ParticipantSeriesUserStats;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ParticipantSeriesUserStats &&
            const DeepCollectionEquality().equals(
              other.metrics,
              _this.metrics,
            ) &&
            const DeepCollectionEquality().equals(
              other.metricsMeta,
              _this.metricsMeta,
            ) &&
            const DeepCollectionEquality().equals(
              other.metricsOrder,
              _this.metricsOrder,
            ) &&
            const DeepCollectionEquality().equals(
              other.thresholds,
              _this.thresholds,
            ));
  }

  @override
  int get hashCode {
    final _this = this as ParticipantSeriesUserStats;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.metrics),
      const DeepCollectionEquality().hash(_this.metricsMeta),
      const DeepCollectionEquality().hash(_this.metricsOrder),
      const DeepCollectionEquality().hash(_this.thresholds),
    );
  }

  @override
  String toString() {
    final _this = this as ParticipantSeriesUserStats;
    return 'ParticipantSeriesUserStats(metrics: ${_this.metrics}, metricsMeta: ${_this.metricsMeta}, metricsOrder: ${_this.metricsOrder}, thresholds: ${_this.thresholds})';
  }
}
