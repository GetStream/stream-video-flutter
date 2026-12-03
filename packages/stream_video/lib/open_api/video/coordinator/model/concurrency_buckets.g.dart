// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'concurrency_buckets.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConcurrencyBuckets _$ConcurrencyBucketsFromJson(Map<String, dynamic> json) =>
    ConcurrencyBuckets(
      bucketMinutes: (json['bucket_minutes'] as num).toInt(),
      max: (json['max'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      start: json['start'] as String,
    );

Map<String, dynamic> _$ConcurrencyBucketsToJson(ConcurrencyBuckets instance) =>
    <String, dynamic>{
      'bucket_minutes': instance.bucketMinutes,
      'max': instance.max,
      'start': instance.start,
    };
