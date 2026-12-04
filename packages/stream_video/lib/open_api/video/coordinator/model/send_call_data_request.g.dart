// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_call_data_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendCallDataRequest _$SendCallDataRequestFromJson(Map<String, dynamic> json) =>
    SendCallDataRequest(
      data: json['data'] as Map<String, dynamic>?,
      seq: (json['seq'] as num).toInt(),
      topic: json['topic'] as String,
      userSessionId: json['user_session_id'] as String,
    );

Map<String, dynamic> _$SendCallDataRequestToJson(
  SendCallDataRequest instance,
) => <String, dynamic>{
  'data': instance.data,
  'seq': instance.seq,
  'topic': instance.topic,
  'user_session_id': instance.userSessionId,
};
