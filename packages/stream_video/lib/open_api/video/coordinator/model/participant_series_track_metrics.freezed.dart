// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participant_series_track_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParticipantSeriesTrackMetrics {
  @override
  bool operator ==(Object other) {
    final _this = this as ParticipantSeriesTrackMetrics;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ParticipantSeriesTrackMetrics &&
            (identical(other.codec, _this.codec) ||
                other.codec == _this.codec) &&
            (identical(other.label, _this.label) ||
                other.label == _this.label) &&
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
            (identical(other.rid, _this.rid) || other.rid == _this.rid) &&
            const DeepCollectionEquality().equals(
              other.thresholds,
              _this.thresholds,
            ) &&
            (identical(other.trackId, _this.trackId) ||
                other.trackId == _this.trackId) &&
            (identical(other.trackType, _this.trackType) ||
                other.trackType == _this.trackType));
  }

  @override
  int get hashCode {
    final _this = this as ParticipantSeriesTrackMetrics;
    return Object.hash(
      runtimeType,
      _this.codec,
      _this.label,
      const DeepCollectionEquality().hash(_this.metrics),
      const DeepCollectionEquality().hash(_this.metricsMeta),
      const DeepCollectionEquality().hash(_this.metricsOrder),
      _this.rid,
      const DeepCollectionEquality().hash(_this.thresholds),
      _this.trackId,
      _this.trackType,
    );
  }

  @override
  String toString() {
    final _this = this as ParticipantSeriesTrackMetrics;
    return 'ParticipantSeriesTrackMetrics(codec: ${_this.codec}, label: ${_this.label}, metrics: ${_this.metrics}, metricsMeta: ${_this.metricsMeta}, metricsOrder: ${_this.metricsOrder}, rid: ${_this.rid}, thresholds: ${_this.thresholds}, trackId: ${_this.trackId}, trackType: ${_this.trackType})';
  }
}
