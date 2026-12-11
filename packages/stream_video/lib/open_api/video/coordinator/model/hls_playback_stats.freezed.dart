// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hls_playback_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HLSPlaybackStats {
  @override
  bool operator ==(Object other) {
    final _this = this as HLSPlaybackStats;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HLSPlaybackStats &&
            (identical(other.bitrateKbps, _this.bitrateKbps) ||
                other.bitrateKbps == _this.bitrateKbps) &&
            (identical(other.bufferLengthMs, _this.bufferLengthMs) ||
                other.bufferLengthMs == _this.bufferLengthMs) &&
            (identical(other.droppedFrames, _this.droppedFrames) ||
                other.droppedFrames == _this.droppedFrames) &&
            (identical(other.height, _this.height) ||
                other.height == _this.height) &&
            (identical(other.liveLatencyMs, _this.liveLatencyMs) ||
                other.liveLatencyMs == _this.liveLatencyMs) &&
            (identical(other.maxStallDurationMs, _this.maxStallDurationMs) ||
                other.maxStallDurationMs == _this.maxStallDurationMs) &&
            (identical(other.stallCount, _this.stallCount) ||
                other.stallCount == _this.stallCount) &&
            (identical(other.stallDurationMs, _this.stallDurationMs) ||
                other.stallDurationMs == _this.stallDurationMs) &&
            (identical(other.watchDurationMs, _this.watchDurationMs) ||
                other.watchDurationMs == _this.watchDurationMs) &&
            (identical(other.width, _this.width) ||
                other.width == _this.width));
  }

  @override
  int get hashCode {
    final _this = this as HLSPlaybackStats;
    return Object.hash(
      runtimeType,
      _this.bitrateKbps,
      _this.bufferLengthMs,
      _this.droppedFrames,
      _this.height,
      _this.liveLatencyMs,
      _this.maxStallDurationMs,
      _this.stallCount,
      _this.stallDurationMs,
      _this.watchDurationMs,
      _this.width,
    );
  }

  @override
  String toString() {
    final _this = this as HLSPlaybackStats;
    return 'HLSPlaybackStats(bitrateKbps: ${_this.bitrateKbps}, bufferLengthMs: ${_this.bufferLengthMs}, droppedFrames: ${_this.droppedFrames}, height: ${_this.height}, liveLatencyMs: ${_this.liveLatencyMs}, maxStallDurationMs: ${_this.maxStallDurationMs}, stallCount: ${_this.stallCount}, stallDurationMs: ${_this.stallDurationMs}, watchDurationMs: ${_this.watchDurationMs}, width: ${_this.width})';
  }
}
