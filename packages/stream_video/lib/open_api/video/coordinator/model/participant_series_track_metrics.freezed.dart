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
  /// Create a copy of ParticipantSeriesTrackMetrics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ParticipantSeriesTrackMetricsCopyWith<ParticipantSeriesTrackMetrics>
  get copyWith =>
      _$ParticipantSeriesTrackMetricsCopyWithImpl<
        ParticipantSeriesTrackMetrics
      >(this as ParticipantSeriesTrackMetrics, _$identity);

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

/// @nodoc
abstract mixin class $ParticipantSeriesTrackMetricsCopyWith<$Res> {
  factory $ParticipantSeriesTrackMetricsCopyWith(
    ParticipantSeriesTrackMetrics value,
    $Res Function(ParticipantSeriesTrackMetrics) _then,
  ) = _$ParticipantSeriesTrackMetricsCopyWithImpl;
  @useResult
  $Res call({
    String? codec,
    String? label,
    Map<String, List<List<double>>>? metrics,
    Map<String, MetricDescriptor>? metricsMeta,
    List<String>? metricsOrder,
    String? rid,
    Map<String, List<MetricThreshold>>? thresholds,
    String trackId,
    String? trackType,
  });
}

/// @nodoc
class _$ParticipantSeriesTrackMetricsCopyWithImpl<$Res>
    implements $ParticipantSeriesTrackMetricsCopyWith<$Res> {
  _$ParticipantSeriesTrackMetricsCopyWithImpl(this._self, this._then);

  final ParticipantSeriesTrackMetrics _self;
  final $Res Function(ParticipantSeriesTrackMetrics) _then;

  /// Create a copy of ParticipantSeriesTrackMetrics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? codec = freezed,
    Object? label = freezed,
    Object? metrics = freezed,
    Object? metricsMeta = freezed,
    Object? metricsOrder = freezed,
    Object? rid = freezed,
    Object? thresholds = freezed,
    Object? trackId = null,
    Object? trackType = freezed,
  }) {
    return _then(
      ParticipantSeriesTrackMetrics(
        codec: freezed == codec
            ? _self.codec
            : codec // ignore: cast_nullable_to_non_nullable
                  as String?,
        label: freezed == label
            ? _self.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String?,
        metrics: freezed == metrics
            ? _self.metrics
            : metrics // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<List<double>>>?,
        metricsMeta: freezed == metricsMeta
            ? _self.metricsMeta
            : metricsMeta // ignore: cast_nullable_to_non_nullable
                  as Map<String, MetricDescriptor>?,
        metricsOrder: freezed == metricsOrder
            ? _self.metricsOrder
            : metricsOrder // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        rid: freezed == rid
            ? _self.rid
            : rid // ignore: cast_nullable_to_non_nullable
                  as String?,
        thresholds: freezed == thresholds
            ? _self.thresholds
            : thresholds // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<MetricThreshold>>?,
        trackId: null == trackId
            ? _self.trackId
            : trackId // ignore: cast_nullable_to_non_nullable
                  as String,
        trackType: freezed == trackType
            ? _self.trackType
            : trackType // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
