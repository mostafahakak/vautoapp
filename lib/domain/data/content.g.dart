// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ContentImpl _$$ContentImplFromJson(Map<String, dynamic> json) =>
    _$ContentImpl(
      name: json['name'] as String? ?? '',
      buyAt: json['buyAt'] as String? ?? '',
      expireAt: json['expireAt'] as String? ?? '',
      via: json['via'] as String? ?? '',
      type: json['type'] as String? ?? '',
      degree: json['degree'] as String? ?? '',
      date: json['date'] as String? ?? '',
      averageDegree: json['average_degree'] as String? ?? '',
      rank: json['rank'] as String? ?? '',
      views: json['views'] as num? ?? 0,
      sessions: (json['sessions'] as List<dynamic>?)
              ?.map((e) => Session.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$ContentImplToJson(_$ContentImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'buyAt': instance.buyAt,
      'expireAt': instance.expireAt,
      'via': instance.via,
      'type': instance.type,
      'degree': instance.degree,
      'date': instance.date,
      'average_degree': instance.averageDegree,
      'rank': instance.rank,
      'views': instance.views,
      'sessions': instance.sessions,
    };
