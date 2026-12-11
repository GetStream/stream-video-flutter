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
