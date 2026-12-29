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
