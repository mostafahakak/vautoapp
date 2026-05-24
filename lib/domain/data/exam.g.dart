// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exam.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ExamImpl _$$ExamImplFromJson(Map<String, dynamic> json) => _$ExamImpl(
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      views: json['views'] as num? ?? 0,
      date: json['date'] as String? ?? '',
      averageDegree: json['averageDegree'] as String? ?? '',
      status: json['status'] as String? ?? '',
      rank: json['rank'] as String? ?? '',
      degree: json['degree'] as String? ?? '',
    );

Map<String, dynamic> _$$ExamImplToJson(_$ExamImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'type': instance.type,
      'views': instance.views,
      'date': instance.date,
      'averageDegree': instance.averageDegree,
      'status': instance.status,
      'rank': instance.rank,
      'degree': instance.degree,
    };
