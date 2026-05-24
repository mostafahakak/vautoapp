// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SessionImpl _$$SessionImplFromJson(Map<String, dynamic> json) =>
    _$SessionImpl(
      name: json['session_name'] as String? ?? '',
      degree: json['degree'] as String? ?? '',
      averageDegree: json['average_degree'] as String? ?? '',
      rank: json['rank'] as String? ?? '',
      start: json['start'] as String? ?? '',
      end: json['end'] as String? ?? '',
      content: (json['content'] as List<dynamic>?)
              ?.map((e) => Content.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$SessionImplToJson(_$SessionImpl instance) =>
    <String, dynamic>{
      'session_name': instance.name,
      'degree': instance.degree,
      'average_degree': instance.averageDegree,
      'rank': instance.rank,
      'start': instance.start,
      'end': instance.end,
      'content': instance.content,
    };
