// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audience.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Audience {
  /// Create a copy of Audience
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AudienceCopyWith<Audience> get copyWith =>
      _$AudienceCopyWithImpl<Audience>(this as Audience, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Audience;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Audience &&
            (identical(
                  other.avgConcurrentViewers,
                  _this.avgConcurrentViewers,
                ) ||
                other.avgConcurrentViewers == _this.avgConcurrentViewers) &&
            const DeepCollectionEquality().equals(
              other.concurrencyByMinute,
              _this.concurrencyByMinute,
            ) &&
            (identical(
                  other.concurrencyMaxBy5min,
                  _this.concurrencyMaxBy5min,
                ) ||
                other.concurrencyMaxBy5min == _this.concurrencyMaxBy5min) &&
            (identical(other.hoursWatched, _this.hoursWatched) ||
                other.hoursWatched == _this.hoursWatched) &&
            (identical(other.peakAt, _this.peakAt) ||
                other.peakAt == _this.peakAt) &&
            (identical(
                  other.peakConcurrentViewers,
                  _this.peakConcurrentViewers,
                ) ||
                other.peakConcurrentViewers == _this.peakConcurrentViewers) &&
            (identical(
                  other.rampUpMinTo90pctPeak,
                  _this.rampUpMinTo90pctPeak,
                ) ||
                other.rampUpMinTo90pctPeak == _this.rampUpMinTo90pctPeak) &&
            (identical(
                  other.retentionAt90pctMark,
                  _this.retentionAt90pctMark,
                ) ||
                other.retentionAt90pctMark == _this.retentionAt90pctMark) &&
            (identical(other.retentionAtMidpoint, _this.retentionAtMidpoint) ||
                other.retentionAtMidpoint == _this.retentionAtMidpoint) &&
            (identical(other.shape, _this.shape) ||
                other.shape == _this.shape) &&
            (identical(other.uniqueViewers, _this.uniqueViewers) ||
                other.uniqueViewers == _this.uniqueViewers) &&
            (identical(other.viewerConnections, _this.viewerConnections) ||
                other.viewerConnections == _this.viewerConnections));
  }

  @override
  int get hashCode {
    final _this = this as Audience;
    return Object.hash(
      runtimeType,
      _this.avgConcurrentViewers,
      const DeepCollectionEquality().hash(_this.concurrencyByMinute),
      _this.concurrencyMaxBy5min,
      _this.hoursWatched,
      _this.peakAt,
      _this.peakConcurrentViewers,
      _this.rampUpMinTo90pctPeak,
      _this.retentionAt90pctMark,
      _this.retentionAtMidpoint,
      _this.shape,
      _this.uniqueViewers,
      _this.viewerConnections,
    );
  }

  @override
  String toString() {
    final _this = this as Audience;
    return 'Audience(avgConcurrentViewers: ${_this.avgConcurrentViewers}, concurrencyByMinute: ${_this.concurrencyByMinute}, concurrencyMaxBy5min: ${_this.concurrencyMaxBy5min}, hoursWatched: ${_this.hoursWatched}, peakAt: ${_this.peakAt}, peakConcurrentViewers: ${_this.peakConcurrentViewers}, rampUpMinTo90pctPeak: ${_this.rampUpMinTo90pctPeak}, retentionAt90pctMark: ${_this.retentionAt90pctMark}, retentionAtMidpoint: ${_this.retentionAtMidpoint}, shape: ${_this.shape}, uniqueViewers: ${_this.uniqueViewers}, viewerConnections: ${_this.viewerConnections})';
  }
}

/// @nodoc
abstract mixin class $AudienceCopyWith<$Res> {
  factory $AudienceCopyWith(Audience value, $Res Function(Audience) _then) =
      _$AudienceCopyWithImpl;
  @useResult
  $Res call({
    int avgConcurrentViewers,
    List<ConcurrencyMinute> concurrencyByMinute,
    ConcurrencyBuckets? concurrencyMaxBy5min,
    double hoursWatched,
    String? peakAt,
    int peakConcurrentViewers,
    int? rampUpMinTo90pctPeak,
    double? retentionAt90pctMark,
    double? retentionAtMidpoint,
    String? shape,
    int uniqueViewers,
    int viewerConnections,
  });
}

/// @nodoc
class _$AudienceCopyWithImpl<$Res> implements $AudienceCopyWith<$Res> {
  _$AudienceCopyWithImpl(this._self, this._then);

  final Audience _self;
  final $Res Function(Audience) _then;

  /// Create a copy of Audience
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? avgConcurrentViewers = null,
    Object? concurrencyByMinute = null,
    Object? concurrencyMaxBy5min = freezed,
    Object? hoursWatched = null,
    Object? peakAt = freezed,
    Object? peakConcurrentViewers = null,
    Object? rampUpMinTo90pctPeak = freezed,
    Object? retentionAt90pctMark = freezed,
    Object? retentionAtMidpoint = freezed,
    Object? shape = freezed,
    Object? uniqueViewers = null,
    Object? viewerConnections = null,
  }) {
    return _then(
      Audience(
        avgConcurrentViewers: null == avgConcurrentViewers
            ? _self.avgConcurrentViewers
            : avgConcurrentViewers // ignore: cast_nullable_to_non_nullable
                  as int,
        concurrencyByMinute: null == concurrencyByMinute
            ? _self.concurrencyByMinute
            : concurrencyByMinute // ignore: cast_nullable_to_non_nullable
                  as List<ConcurrencyMinute>,
        concurrencyMaxBy5min: freezed == concurrencyMaxBy5min
            ? _self.concurrencyMaxBy5min
            : concurrencyMaxBy5min // ignore: cast_nullable_to_non_nullable
                  as ConcurrencyBuckets?,
        hoursWatched: null == hoursWatched
            ? _self.hoursWatched
            : hoursWatched // ignore: cast_nullable_to_non_nullable
                  as double,
        peakAt: freezed == peakAt
            ? _self.peakAt
            : peakAt // ignore: cast_nullable_to_non_nullable
                  as String?,
        peakConcurrentViewers: null == peakConcurrentViewers
            ? _self.peakConcurrentViewers
            : peakConcurrentViewers // ignore: cast_nullable_to_non_nullable
                  as int,
        rampUpMinTo90pctPeak: freezed == rampUpMinTo90pctPeak
            ? _self.rampUpMinTo90pctPeak
            : rampUpMinTo90pctPeak // ignore: cast_nullable_to_non_nullable
                  as int?,
        retentionAt90pctMark: freezed == retentionAt90pctMark
            ? _self.retentionAt90pctMark
            : retentionAt90pctMark // ignore: cast_nullable_to_non_nullable
                  as double?,
        retentionAtMidpoint: freezed == retentionAtMidpoint
            ? _self.retentionAtMidpoint
            : retentionAtMidpoint // ignore: cast_nullable_to_non_nullable
                  as double?,
        shape: freezed == shape
            ? _self.shape
            : shape // ignore: cast_nullable_to_non_nullable
                  as String?,
        uniqueViewers: null == uniqueViewers
            ? _self.uniqueViewers
            : uniqueViewers // ignore: cast_nullable_to_non_nullable
                  as int,
        viewerConnections: null == viewerConnections
            ? _self.viewerConnections
            : viewerConnections // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
