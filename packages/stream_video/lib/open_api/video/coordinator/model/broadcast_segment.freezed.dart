// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'broadcast_segment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BroadcastSegment {
  /// Create a copy of BroadcastSegment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BroadcastSegmentCopyWith<BroadcastSegment> get copyWith =>
      _$BroadcastSegmentCopyWithImpl<BroadcastSegment>(
        this as BroadcastSegment,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as BroadcastSegment;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BroadcastSegment &&
            (identical(other.avgQualityScore, _this.avgQualityScore) ||
                other.avgQualityScore == _this.avgQualityScore) &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.p5QualityScore, _this.p5QualityScore) ||
                other.p5QualityScore == _this.p5QualityScore) &&
            (identical(other.poorPct, _this.poorPct) ||
                other.poorPct == _this.poorPct) &&
            (identical(other.sessions, _this.sessions) ||
                other.sessions == _this.sessions) &&
            (identical(other.sharePct, _this.sharePct) ||
                other.sharePct == _this.sharePct) &&
            (identical(other.watchSharePct, _this.watchSharePct) ||
                other.watchSharePct == _this.watchSharePct));
  }

  @override
  int get hashCode {
    final _this = this as BroadcastSegment;
    return Object.hash(
      runtimeType,
      _this.avgQualityScore,
      _this.key,
      _this.p5QualityScore,
      _this.poorPct,
      _this.sessions,
      _this.sharePct,
      _this.watchSharePct,
    );
  }

  @override
  String toString() {
    final _this = this as BroadcastSegment;
    return 'BroadcastSegment(avgQualityScore: ${_this.avgQualityScore}, key: ${_this.key}, p5QualityScore: ${_this.p5QualityScore}, poorPct: ${_this.poorPct}, sessions: ${_this.sessions}, sharePct: ${_this.sharePct}, watchSharePct: ${_this.watchSharePct})';
  }
}

/// @nodoc
abstract mixin class $BroadcastSegmentCopyWith<$Res> {
  factory $BroadcastSegmentCopyWith(
    BroadcastSegment value,
    $Res Function(BroadcastSegment) _then,
  ) = _$BroadcastSegmentCopyWithImpl;
  @useResult
  $Res call({
    double? avgQualityScore,
    String key,
    double? p5QualityScore,
    double? poorPct,
    int sessions,
    double? sharePct,
    double? watchSharePct,
  });
}

/// @nodoc
class _$BroadcastSegmentCopyWithImpl<$Res>
    implements $BroadcastSegmentCopyWith<$Res> {
  _$BroadcastSegmentCopyWithImpl(this._self, this._then);

  final BroadcastSegment _self;
  final $Res Function(BroadcastSegment) _then;

  /// Create a copy of BroadcastSegment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? avgQualityScore = freezed,
    Object? key = null,
    Object? p5QualityScore = freezed,
    Object? poorPct = freezed,
    Object? sessions = null,
    Object? sharePct = freezed,
    Object? watchSharePct = freezed,
  }) {
    return _then(
      BroadcastSegment(
        avgQualityScore: freezed == avgQualityScore
            ? _self.avgQualityScore
            : avgQualityScore // ignore: cast_nullable_to_non_nullable
                  as double?,
        key: null == key
            ? _self.key
            : key // ignore: cast_nullable_to_non_nullable
                  as String,
        p5QualityScore: freezed == p5QualityScore
            ? _self.p5QualityScore
            : p5QualityScore // ignore: cast_nullable_to_non_nullable
                  as double?,
        poorPct: freezed == poorPct
            ? _self.poorPct
            : poorPct // ignore: cast_nullable_to_non_nullable
                  as double?,
        sessions: null == sessions
            ? _self.sessions
            : sessions // ignore: cast_nullable_to_non_nullable
                  as int,
        sharePct: freezed == sharePct
            ? _self.sharePct
            : sharePct // ignore: cast_nullable_to_non_nullable
                  as double?,
        watchSharePct: freezed == watchSharePct
            ? _self.watchSharePct
            : watchSharePct // ignore: cast_nullable_to_non_nullable
                  as double?,
      ),
    );
  }
}
