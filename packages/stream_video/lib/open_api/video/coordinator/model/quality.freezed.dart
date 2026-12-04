// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quality.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Quality {
  /// Create a copy of Quality
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QualityCopyWith<Quality> get copyWith =>
      _$QualityCopyWithImpl<Quality>(this as Quality, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Quality;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Quality &&
            (identical(
                  other.connectionAvgJitterMs,
                  _this.connectionAvgJitterMs,
                ) ||
                other.connectionAvgJitterMs == _this.connectionAvgJitterMs) &&
            (identical(
                  other.connectionAvgLatencyMs,
                  _this.connectionAvgLatencyMs,
                ) ||
                other.connectionAvgLatencyMs == _this.connectionAvgLatencyMs) &&
            const DeepCollectionEquality().equals(
              other.interruptionIncidents,
              _this.interruptionIncidents,
            ) &&
            (identical(other.p50QualityScore, _this.p50QualityScore) ||
                other.p50QualityScore == _this.p50QualityScore) &&
            (identical(other.p5QualityScore, _this.p5QualityScore) ||
                other.p5QualityScore == _this.p5QualityScore) &&
            (identical(
                  other.scoreBandsByConnectionPct,
                  _this.scoreBandsByConnectionPct,
                ) ||
                other.scoreBandsByConnectionPct ==
                    _this.scoreBandsByConnectionPct) &&
            (identical(
                  other.scoreBandsByWatchTimePct,
                  _this.scoreBandsByWatchTimePct,
                ) ||
                other.scoreBandsByWatchTimePct ==
                    _this.scoreBandsByWatchTimePct) &&
            (identical(
                  other.viewerInterruptionNote,
                  _this.viewerInterruptionNote,
                ) ||
                other.viewerInterruptionNote == _this.viewerInterruptionNote) &&
            (identical(
                  other.viewerInterruptionRatePct,
                  _this.viewerInterruptionRatePct,
                ) ||
                other.viewerInterruptionRatePct ==
                    _this.viewerInterruptionRatePct));
  }

  @override
  int get hashCode {
    final _this = this as Quality;
    return Object.hash(
      runtimeType,
      _this.connectionAvgJitterMs,
      _this.connectionAvgLatencyMs,
      const DeepCollectionEquality().hash(_this.interruptionIncidents),
      _this.p50QualityScore,
      _this.p5QualityScore,
      _this.scoreBandsByConnectionPct,
      _this.scoreBandsByWatchTimePct,
      _this.viewerInterruptionNote,
      _this.viewerInterruptionRatePct,
    );
  }

  @override
  String toString() {
    final _this = this as Quality;
    return 'Quality(connectionAvgJitterMs: ${_this.connectionAvgJitterMs}, connectionAvgLatencyMs: ${_this.connectionAvgLatencyMs}, interruptionIncidents: ${_this.interruptionIncidents}, p50QualityScore: ${_this.p50QualityScore}, p5QualityScore: ${_this.p5QualityScore}, scoreBandsByConnectionPct: ${_this.scoreBandsByConnectionPct}, scoreBandsByWatchTimePct: ${_this.scoreBandsByWatchTimePct}, viewerInterruptionNote: ${_this.viewerInterruptionNote}, viewerInterruptionRatePct: ${_this.viewerInterruptionRatePct})';
  }
}

/// @nodoc
abstract mixin class $QualityCopyWith<$Res> {
  factory $QualityCopyWith(Quality value, $Res Function(Quality) _then) =
      _$QualityCopyWithImpl;
  @useResult
  $Res call({
    Percentiles connectionAvgJitterMs,
    Percentiles connectionAvgLatencyMs,
    List<Incident> interruptionIncidents,
    double? p50QualityScore,
    double? p5QualityScore,
    ScoreBands scoreBandsByConnectionPct,
    ScoreBands scoreBandsByWatchTimePct,
    String viewerInterruptionNote,
    double? viewerInterruptionRatePct,
  });
}

/// @nodoc
class _$QualityCopyWithImpl<$Res> implements $QualityCopyWith<$Res> {
  _$QualityCopyWithImpl(this._self, this._then);

  final Quality _self;
  final $Res Function(Quality) _then;

  /// Create a copy of Quality
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? connectionAvgJitterMs = null,
    Object? connectionAvgLatencyMs = null,
    Object? interruptionIncidents = null,
    Object? p50QualityScore = freezed,
    Object? p5QualityScore = freezed,
    Object? scoreBandsByConnectionPct = null,
    Object? scoreBandsByWatchTimePct = null,
    Object? viewerInterruptionNote = null,
    Object? viewerInterruptionRatePct = freezed,
  }) {
    return _then(
      Quality(
        connectionAvgJitterMs: null == connectionAvgJitterMs
            ? _self.connectionAvgJitterMs
            : connectionAvgJitterMs // ignore: cast_nullable_to_non_nullable
                  as Percentiles,
        connectionAvgLatencyMs: null == connectionAvgLatencyMs
            ? _self.connectionAvgLatencyMs
            : connectionAvgLatencyMs // ignore: cast_nullable_to_non_nullable
                  as Percentiles,
        interruptionIncidents: null == interruptionIncidents
            ? _self.interruptionIncidents
            : interruptionIncidents // ignore: cast_nullable_to_non_nullable
                  as List<Incident>,
        p50QualityScore: freezed == p50QualityScore
            ? _self.p50QualityScore
            : p50QualityScore // ignore: cast_nullable_to_non_nullable
                  as double?,
        p5QualityScore: freezed == p5QualityScore
            ? _self.p5QualityScore
            : p5QualityScore // ignore: cast_nullable_to_non_nullable
                  as double?,
        scoreBandsByConnectionPct: null == scoreBandsByConnectionPct
            ? _self.scoreBandsByConnectionPct
            : scoreBandsByConnectionPct // ignore: cast_nullable_to_non_nullable
                  as ScoreBands,
        scoreBandsByWatchTimePct: null == scoreBandsByWatchTimePct
            ? _self.scoreBandsByWatchTimePct
            : scoreBandsByWatchTimePct // ignore: cast_nullable_to_non_nullable
                  as ScoreBands,
        viewerInterruptionNote: null == viewerInterruptionNote
            ? _self.viewerInterruptionNote
            : viewerInterruptionNote // ignore: cast_nullable_to_non_nullable
                  as String,
        viewerInterruptionRatePct: freezed == viewerInterruptionRatePct
            ? _self.viewerInterruptionRatePct
            : viewerInterruptionRatePct // ignore: cast_nullable_to_non_nullable
                  as double?,
      ),
    );
  }
}
