// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participant_series_subscriber_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParticipantSeriesSubscriberStats {
  /// Create a copy of ParticipantSeriesSubscriberStats
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ParticipantSeriesSubscriberStatsCopyWith<ParticipantSeriesSubscriberStats>
  get copyWith =>
      _$ParticipantSeriesSubscriberStatsCopyWithImpl<
        ParticipantSeriesSubscriberStats
      >(this as ParticipantSeriesSubscriberStats, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ParticipantSeriesSubscriberStats;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ParticipantSeriesSubscriberStats &&
            const DeepCollectionEquality().equals(other.global, _this.global) &&
            const DeepCollectionEquality().equals(
              other.globalMeta,
              _this.globalMeta,
            ) &&
            const DeepCollectionEquality().equals(
              other.globalMetricsOrder,
              _this.globalMetricsOrder,
            ) &&
            const DeepCollectionEquality().equals(
              other.globalThresholds,
              _this.globalThresholds,
            ) &&
            const DeepCollectionEquality().equals(
              other.subscriptions,
              _this.subscriptions,
            ));
  }

  @override
  int get hashCode {
    final _this = this as ParticipantSeriesSubscriberStats;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.global),
      const DeepCollectionEquality().hash(_this.globalMeta),
      const DeepCollectionEquality().hash(_this.globalMetricsOrder),
      const DeepCollectionEquality().hash(_this.globalThresholds),
      const DeepCollectionEquality().hash(_this.subscriptions),
    );
  }

  @override
  String toString() {
    final _this = this as ParticipantSeriesSubscriberStats;
    return 'ParticipantSeriesSubscriberStats(global: ${_this.global}, globalMeta: ${_this.globalMeta}, globalMetricsOrder: ${_this.globalMetricsOrder}, globalThresholds: ${_this.globalThresholds}, subscriptions: ${_this.subscriptions})';
  }
}

/// @nodoc
abstract mixin class $ParticipantSeriesSubscriberStatsCopyWith<$Res> {
  factory $ParticipantSeriesSubscriberStatsCopyWith(
    ParticipantSeriesSubscriberStats value,
    $Res Function(ParticipantSeriesSubscriberStats) _then,
  ) = _$ParticipantSeriesSubscriberStatsCopyWithImpl;
  @useResult
  $Res call({
    Map<String, List<List<double>>>? global,
    Map<String, MetricDescriptor>? globalMeta,
    List<String>? globalMetricsOrder,
    Map<String, List<MetricThreshold>>? globalThresholds,
    List<ParticipantSeriesSubscriptionTrackMetrics>? subscriptions,
  });
}

/// @nodoc
class _$ParticipantSeriesSubscriberStatsCopyWithImpl<$Res>
    implements $ParticipantSeriesSubscriberStatsCopyWith<$Res> {
  _$ParticipantSeriesSubscriberStatsCopyWithImpl(this._self, this._then);

  final ParticipantSeriesSubscriberStats _self;
  final $Res Function(ParticipantSeriesSubscriberStats) _then;

  /// Create a copy of ParticipantSeriesSubscriberStats
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? global = freezed,
    Object? globalMeta = freezed,
    Object? globalMetricsOrder = freezed,
    Object? globalThresholds = freezed,
    Object? subscriptions = freezed,
  }) {
    return _then(
      ParticipantSeriesSubscriberStats(
        global: freezed == global
            ? _self.global
            : global // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<List<double>>>?,
        globalMeta: freezed == globalMeta
            ? _self.globalMeta
            : globalMeta // ignore: cast_nullable_to_non_nullable
                  as Map<String, MetricDescriptor>?,
        globalMetricsOrder: freezed == globalMetricsOrder
            ? _self.globalMetricsOrder
            : globalMetricsOrder // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        globalThresholds: freezed == globalThresholds
            ? _self.globalThresholds
            : globalThresholds // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<MetricThreshold>>?,
        subscriptions: freezed == subscriptions
            ? _self.subscriptions
            : subscriptions // ignore: cast_nullable_to_non_nullable
                  as List<ParticipantSeriesSubscriptionTrackMetrics>?,
      ),
    );
  }
}
