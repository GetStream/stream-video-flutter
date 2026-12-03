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
  /// Create a copy of HLSPlaybackStats
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HLSPlaybackStatsCopyWith<HLSPlaybackStats> get copyWith =>
      _$HLSPlaybackStatsCopyWithImpl<HLSPlaybackStats>(
        this as HLSPlaybackStats,
        _$identity,
      );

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

/// @nodoc
abstract mixin class $HLSPlaybackStatsCopyWith<$Res> {
  factory $HLSPlaybackStatsCopyWith(
    HLSPlaybackStats value,
    $Res Function(HLSPlaybackStats) _then,
  ) = _$HLSPlaybackStatsCopyWithImpl;
  @useResult
  $Res call({
    int bitrateKbps,
    int bufferLengthMs,
    int droppedFrames,
    int height,
    int liveLatencyMs,
    int maxStallDurationMs,
    int stallCount,
    int stallDurationMs,
    int watchDurationMs,
    int width,
  });
}

/// @nodoc
class _$HLSPlaybackStatsCopyWithImpl<$Res>
    implements $HLSPlaybackStatsCopyWith<$Res> {
  _$HLSPlaybackStatsCopyWithImpl(this._self, this._then);

  final HLSPlaybackStats _self;
  final $Res Function(HLSPlaybackStats) _then;

  /// Create a copy of HLSPlaybackStats
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? bitrateKbps = null,
    Object? bufferLengthMs = null,
    Object? droppedFrames = null,
    Object? height = null,
    Object? liveLatencyMs = null,
    Object? maxStallDurationMs = null,
    Object? stallCount = null,
    Object? stallDurationMs = null,
    Object? watchDurationMs = null,
    Object? width = null,
  }) {
    return _then(
      HLSPlaybackStats(
        bitrateKbps: null == bitrateKbps
            ? _self.bitrateKbps
            : bitrateKbps // ignore: cast_nullable_to_non_nullable
                  as int,
        bufferLengthMs: null == bufferLengthMs
            ? _self.bufferLengthMs
            : bufferLengthMs // ignore: cast_nullable_to_non_nullable
                  as int,
        droppedFrames: null == droppedFrames
            ? _self.droppedFrames
            : droppedFrames // ignore: cast_nullable_to_non_nullable
                  as int,
        height: null == height
            ? _self.height
            : height // ignore: cast_nullable_to_non_nullable
                  as int,
        liveLatencyMs: null == liveLatencyMs
            ? _self.liveLatencyMs
            : liveLatencyMs // ignore: cast_nullable_to_non_nullable
                  as int,
        maxStallDurationMs: null == maxStallDurationMs
            ? _self.maxStallDurationMs
            : maxStallDurationMs // ignore: cast_nullable_to_non_nullable
                  as int,
        stallCount: null == stallCount
            ? _self.stallCount
            : stallCount // ignore: cast_nullable_to_non_nullable
                  as int,
        stallDurationMs: null == stallDurationMs
            ? _self.stallDurationMs
            : stallDurationMs // ignore: cast_nullable_to_non_nullable
                  as int,
        watchDurationMs: null == watchDurationMs
            ? _self.watchDurationMs
            : watchDurationMs // ignore: cast_nullable_to_non_nullable
                  as int,
        width: null == width
            ? _self.width
            : width // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
