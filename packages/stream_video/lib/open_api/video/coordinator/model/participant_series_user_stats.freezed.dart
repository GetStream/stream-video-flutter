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
  /// Create a copy of ParticipantSeriesUserStats
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ParticipantSeriesUserStatsCopyWith<ParticipantSeriesUserStats>
  get copyWith =>
      _$ParticipantSeriesUserStatsCopyWithImpl<ParticipantSeriesUserStats>(
        this as ParticipantSeriesUserStats,
        _$identity,
      );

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

/// @nodoc
abstract mixin class $ParticipantSeriesUserStatsCopyWith<$Res> {
  factory $ParticipantSeriesUserStatsCopyWith(
    ParticipantSeriesUserStats value,
    $Res Function(ParticipantSeriesUserStats) _then,
  ) = _$ParticipantSeriesUserStatsCopyWithImpl;
  @useResult
  $Res call({
    Map<String, List<List<double>>>? metrics,
    Map<String, MetricDescriptor>? metricsMeta,
    List<String>? metricsOrder,
    Map<String, List<MetricThreshold>>? thresholds,
  });
}

/// @nodoc
class _$ParticipantSeriesUserStatsCopyWithImpl<$Res>
    implements $ParticipantSeriesUserStatsCopyWith<$Res> {
  _$ParticipantSeriesUserStatsCopyWithImpl(this._self, this._then);

  final ParticipantSeriesUserStats _self;
  final $Res Function(ParticipantSeriesUserStats) _then;

  /// Create a copy of ParticipantSeriesUserStats
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? metrics = freezed,
    Object? metricsMeta = freezed,
    Object? metricsOrder = freezed,
    Object? thresholds = freezed,
  }) {
    return _then(
      ParticipantSeriesUserStats(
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
        thresholds: freezed == thresholds
            ? _self.thresholds
            : thresholds // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<MetricThreshold>>?,
      ),
    );
  }
}
