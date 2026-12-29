// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'viewer_behavior.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ViewerBehavior {
  @override
  bool operator ==(Object other) {
    final _this = this as ViewerBehavior;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ViewerBehavior &&
            (identical(other.bounceRatePct, _this.bounceRatePct) ||
                other.bounceRatePct == _this.bounceRatePct) &&
            (identical(
                  other.connectionDurationP50S,
                  _this.connectionDurationP50S,
                ) ||
                other.connectionDurationP50S == _this.connectionDurationP50S) &&
            (identical(
                  other.connectionsPerViewerMean,
                  _this.connectionsPerViewerMean,
                ) ||
                other.connectionsPerViewerMean ==
                    _this.connectionsPerViewerMean) &&
            (identical(
                  other.connectionsUnder30sPct,
                  _this.connectionsUnder30sPct,
                ) ||
                other.connectionsUnder30sPct == _this.connectionsUnder30sPct) &&
            (identical(other.medianWatchMin, _this.medianWatchMin) ||
                other.medianWatchMin == _this.medianWatchMin) &&
            (identical(other.note, _this.note) || other.note == _this.note) &&
            (identical(other.p90WatchMin, _this.p90WatchMin) ||
                other.p90WatchMin == _this.p90WatchMin) &&
            (identical(other.returnVisitRatePct, _this.returnVisitRatePct) ||
                other.returnVisitRatePct == _this.returnVisitRatePct));
  }

  @override
  int get hashCode {
    final _this = this as ViewerBehavior;
    return Object.hash(
      runtimeType,
      _this.bounceRatePct,
      _this.connectionDurationP50S,
      _this.connectionsPerViewerMean,
      _this.connectionsUnder30sPct,
      _this.medianWatchMin,
      _this.note,
      _this.p90WatchMin,
      _this.returnVisitRatePct,
    );
  }

  @override
  String toString() {
    final _this = this as ViewerBehavior;
    return 'ViewerBehavior(bounceRatePct: ${_this.bounceRatePct}, connectionDurationP50S: ${_this.connectionDurationP50S}, connectionsPerViewerMean: ${_this.connectionsPerViewerMean}, connectionsUnder30sPct: ${_this.connectionsUnder30sPct}, medianWatchMin: ${_this.medianWatchMin}, note: ${_this.note}, p90WatchMin: ${_this.p90WatchMin}, returnVisitRatePct: ${_this.returnVisitRatePct})';
  }
}
