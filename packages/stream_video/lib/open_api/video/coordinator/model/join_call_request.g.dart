// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_call_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JoinCallRequest _$JoinCallRequestFromJson(Map<String, dynamic> json) =>
    JoinCallRequest(
      create: json['create'] as bool?,
      data: json['data'] == null
          ? null
          : CallRequest.fromJson(json['data'] as Map<String, dynamic>),
      e2ee: json['e2ee'] as bool?,
      hintHighScaleLivestreamPublisher:
          json['hint_high_scale_livestream_publisher'] as bool?,
      location: json['location'] as String,
      membersLimit: (json['members_limit'] as num?)?.toInt(),
      migratingFrom: json['migrating_from'] as String?,
      migratingFromList: (json['migrating_from_list'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      notify: json['notify'] as bool?,
      playbackCapabilities: (json['playback_capabilities'] as List<dynamic>?)
          ?.map((e) => e as JoinCallRequestPlaybackCapabilities)
          .toList(),
      prefer: json['prefer'] as JoinCallRequestPrefer?,
      ring: json['ring'] as bool?,
      ringId: json['ring_id'] as String?,
      unifiedSessionId: json['unified_session_id'] as String?,
      video: json['video'] as bool?,
    );

Map<String, dynamic> _$JoinCallRequestToJson(JoinCallRequest instance) =>
    <String, dynamic>{
      'create': instance.create,
      'data': instance.data?.toJson(),
      'e2ee': instance.e2ee,
      'hint_high_scale_livestream_publisher':
          instance.hintHighScaleLivestreamPublisher,
      'location': instance.location,
      'members_limit': instance.membersLimit,
      'migrating_from': instance.migratingFrom,
      'migrating_from_list': instance.migratingFromList,
      'notify': instance.notify,
      'playback_capabilities': instance.playbackCapabilities,
      'prefer': instance.prefer,
      'ring': instance.ring,
      'ring_id': ?instance.ringId,
      'unified_session_id': instance.unifiedSessionId,
      'video': instance.video,
    };
