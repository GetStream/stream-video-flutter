// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'broadcast_digest.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BroadcastDigest {
  /// Create a copy of BroadcastDigest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BroadcastDigestCopyWith<BroadcastDigest> get copyWith =>
      _$BroadcastDigestCopyWithImpl<BroadcastDigest>(
        this as BroadcastDigest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as BroadcastDigest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BroadcastDigest &&
            (identical(other.audience, _this.audience) ||
                other.audience == _this.audience) &&
            (identical(other.broadcast, _this.broadcast) ||
                other.broadcast == _this.broadcast) &&
            (identical(other.coverage, _this.coverage) ||
                other.coverage == _this.coverage) &&
            (identical(other.joins, _this.joins) ||
                other.joins == _this.joins) &&
            (identical(other.poorTail, _this.poorTail) ||
                other.poorTail == _this.poorTail) &&
            (identical(other.quality, _this.quality) ||
                other.quality == _this.quality) &&
            (identical(other.schemaVersion, _this.schemaVersion) ||
                other.schemaVersion == _this.schemaVersion) &&
            (identical(other.segments, _this.segments) ||
                other.segments == _this.segments) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.viewers, _this.viewers) ||
                other.viewers == _this.viewers));
  }

  @override
  int get hashCode {
    final _this = this as BroadcastDigest;
    return Object.hash(
      runtimeType,
      _this.audience,
      _this.broadcast,
      _this.coverage,
      _this.joins,
      _this.poorTail,
      _this.quality,
      _this.schemaVersion,
      _this.segments,
      _this.source,
      _this.viewers,
    );
  }

  @override
  String toString() {
    final _this = this as BroadcastDigest;
    return 'BroadcastDigest(audience: ${_this.audience}, broadcast: ${_this.broadcast}, coverage: ${_this.coverage}, joins: ${_this.joins}, poorTail: ${_this.poorTail}, quality: ${_this.quality}, schemaVersion: ${_this.schemaVersion}, segments: ${_this.segments}, source: ${_this.source}, viewers: ${_this.viewers})';
  }
}

/// @nodoc
abstract mixin class $BroadcastDigestCopyWith<$Res> {
  factory $BroadcastDigestCopyWith(
    BroadcastDigest value,
    $Res Function(BroadcastDigest) _then,
  ) = _$BroadcastDigestCopyWithImpl;
  @useResult
  $Res call({
    Audience audience,
    BroadcastInfo broadcast,
    Coverage coverage,
    Joins joins,
    PoorTail poorTail,
    Quality quality,
    String schemaVersion,
    Segments segments,
    SourceHealth source,
    ViewerBehavior viewers,
  });
}

/// @nodoc
class _$BroadcastDigestCopyWithImpl<$Res>
    implements $BroadcastDigestCopyWith<$Res> {
  _$BroadcastDigestCopyWithImpl(this._self, this._then);

  final BroadcastDigest _self;
  final $Res Function(BroadcastDigest) _then;

  /// Create a copy of BroadcastDigest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? audience = null,
    Object? broadcast = null,
    Object? coverage = null,
    Object? joins = null,
    Object? poorTail = null,
    Object? quality = null,
    Object? schemaVersion = null,
    Object? segments = null,
    Object? source = null,
    Object? viewers = null,
  }) {
    return _then(
      BroadcastDigest(
        audience: null == audience
            ? _self.audience
            : audience // ignore: cast_nullable_to_non_nullable
                  as Audience,
        broadcast: null == broadcast
            ? _self.broadcast
            : broadcast // ignore: cast_nullable_to_non_nullable
                  as BroadcastInfo,
        coverage: null == coverage
            ? _self.coverage
            : coverage // ignore: cast_nullable_to_non_nullable
                  as Coverage,
        joins: null == joins
            ? _self.joins
            : joins // ignore: cast_nullable_to_non_nullable
                  as Joins,
        poorTail: null == poorTail
            ? _self.poorTail
            : poorTail // ignore: cast_nullable_to_non_nullable
                  as PoorTail,
        quality: null == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as Quality,
        schemaVersion: null == schemaVersion
            ? _self.schemaVersion
            : schemaVersion // ignore: cast_nullable_to_non_nullable
                  as String,
        segments: null == segments
            ? _self.segments
            : segments // ignore: cast_nullable_to_non_nullable
                  as Segments,
        source: null == source
            ? _self.source
            : source // ignore: cast_nullable_to_non_nullable
                  as SourceHealth,
        viewers: null == viewers
            ? _self.viewers
            : viewers // ignore: cast_nullable_to_non_nullable
                  as ViewerBehavior,
      ),
    );
  }
}
