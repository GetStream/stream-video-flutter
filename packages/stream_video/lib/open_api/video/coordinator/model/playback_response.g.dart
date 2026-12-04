// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaybackResponse _$PlaybackResponseFromJson(Map<String, dynamic> json) =>
    PlaybackResponse(
      playlistUrl: json['playlist_url'] as String,
      reason: json['reason'] as PlaybackResponseReason,
      statsToken: json['stats_token'] as String?,
      type: json['type'] as PlaybackResponseType,
    );

Map<String, dynamic> _$PlaybackResponseToJson(PlaybackResponse instance) =>
    <String, dynamic>{
      'playlist_url': instance.playlistUrl,
      'reason': instance.reason,
      'stats_token': instance.statsToken,
      'type': instance.type,
    };
