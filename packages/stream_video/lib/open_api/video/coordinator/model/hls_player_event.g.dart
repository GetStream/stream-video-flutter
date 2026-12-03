// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hls_player_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HLSPlayerEvent _$HLSPlayerEventFromJson(Map<String, dynamic> json) =>
    HLSPlayerEvent(
      data: json['data'] as Map<String, dynamic>?,
      timestamp: (json['timestamp'] as num).toInt(),
      type: json['type'] as String,
    );

Map<String, dynamic> _$HLSPlayerEventToJson(HLSPlayerEvent instance) =>
    <String, dynamic>{
      'data': instance.data,
      'timestamp': instance.timestamp,
      'type': instance.type,
    };
