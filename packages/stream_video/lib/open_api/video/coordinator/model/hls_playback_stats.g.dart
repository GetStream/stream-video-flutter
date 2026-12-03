// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hls_playback_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HLSPlaybackStats _$HLSPlaybackStatsFromJson(Map<String, dynamic> json) =>
    HLSPlaybackStats(
      bitrateKbps: (json['bitrate_kbps'] as num).toInt(),
      bufferLengthMs: (json['buffer_length_ms'] as num).toInt(),
      droppedFrames: (json['dropped_frames'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      liveLatencyMs: (json['live_latency_ms'] as num).toInt(),
      maxStallDurationMs: (json['max_stall_duration_ms'] as num).toInt(),
      stallCount: (json['stall_count'] as num).toInt(),
      stallDurationMs: (json['stall_duration_ms'] as num).toInt(),
      watchDurationMs: (json['watch_duration_ms'] as num).toInt(),
      width: (json['width'] as num).toInt(),
    );

Map<String, dynamic> _$HLSPlaybackStatsToJson(HLSPlaybackStats instance) =>
    <String, dynamic>{
      'bitrate_kbps': instance.bitrateKbps,
      'buffer_length_ms': instance.bufferLengthMs,
      'dropped_frames': instance.droppedFrames,
      'height': instance.height,
      'live_latency_ms': instance.liveLatencyMs,
      'max_stall_duration_ms': instance.maxStallDurationMs,
      'stall_count': instance.stallCount,
      'stall_duration_ms': instance.stallDurationMs,
      'watch_duration_ms': instance.watchDurationMs,
      'width': instance.width,
    };
