// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reject_call_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RejectCallRequest _$RejectCallRequestFromJson(Map<String, dynamic> json) =>
    RejectCallRequest(
      reason: json['reason'] as String?,
      ringId: json['ring_id'] as String?,
    );

Map<String, dynamic> _$RejectCallRequestToJson(RejectCallRequest instance) =>
    <String, dynamic>{'reason': instance.reason, 'ring_id': ?instance.ringId};
