// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'metrics_pct.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MetricsPct {
  /// Create a copy of MetricsPct
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MetricsPctCopyWith<MetricsPct> get copyWith =>
      _$MetricsPctCopyWithImpl<MetricsPct>(this as MetricsPct, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as MetricsPct;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MetricsPct &&
            (identical(other.freezes, _this.freezes) ||
                other.freezes == _this.freezes) &&
            (identical(other.geo, _this.geo) || other.geo == _this.geo) &&
            (identical(other.jitter, _this.jitter) ||
                other.jitter == _this.jitter) &&
            (identical(other.latency, _this.latency) ||
                other.latency == _this.latency) &&
            (identical(other.qualityScore, _this.qualityScore) ||
                other.qualityScore == _this.qualityScore));
  }

  @override
  int get hashCode {
    final _this = this as MetricsPct;
    return Object.hash(
      runtimeType,
      _this.freezes,
      _this.geo,
      _this.jitter,
      _this.latency,
      _this.qualityScore,
    );
  }

  @override
  String toString() {
    final _this = this as MetricsPct;
    return 'MetricsPct(freezes: ${_this.freezes}, geo: ${_this.geo}, jitter: ${_this.jitter}, latency: ${_this.latency}, qualityScore: ${_this.qualityScore})';
  }
}

/// @nodoc
abstract mixin class $MetricsPctCopyWith<$Res> {
  factory $MetricsPctCopyWith(
    MetricsPct value,
    $Res Function(MetricsPct) _then,
  ) = _$MetricsPctCopyWithImpl;
  @useResult
  $Res call({
    double? freezes,
    double? geo,
    double? jitter,
    double? latency,
    double? qualityScore,
  });
}

/// @nodoc
class _$MetricsPctCopyWithImpl<$Res> implements $MetricsPctCopyWith<$Res> {
  _$MetricsPctCopyWithImpl(this._self, this._then);

  final MetricsPct _self;
  final $Res Function(MetricsPct) _then;

  /// Create a copy of MetricsPct
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? freezes = freezed,
    Object? geo = freezed,
    Object? jitter = freezed,
    Object? latency = freezed,
    Object? qualityScore = freezed,
  }) {
    return _then(
      MetricsPct(
        freezes: freezed == freezes
            ? _self.freezes
            : freezes // ignore: cast_nullable_to_non_nullable
                  as double?,
        geo: freezed == geo
            ? _self.geo
            : geo // ignore: cast_nullable_to_non_nullable
                  as double?,
        jitter: freezed == jitter
            ? _self.jitter
            : jitter // ignore: cast_nullable_to_non_nullable
                  as double?,
        latency: freezed == latency
            ? _self.latency
            : latency // ignore: cast_nullable_to_non_nullable
                  as double?,
        qualityScore: freezed == qualityScore
            ? _self.qualityScore
            : qualityScore // ignore: cast_nullable_to_non_nullable
                  as double?,
      ),
    );
  }
}
