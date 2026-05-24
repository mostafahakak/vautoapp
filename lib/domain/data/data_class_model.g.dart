// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_class_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DataClassImpl _$$DataClassImplFromJson(Map<String, dynamic> json) =>
    _$DataClassImpl(
      info: json['info'] == null
          ? const Info()
          : Info.fromJson(json['info'] as Map<String, dynamic>),
      courses: (json['courses'] as List<dynamic>?)
              ?.map((e) => Course.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      exams: (json['exams'] as List<dynamic>?)
              ?.map((e) => Exam.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      statistics: json['statistics'] == null
          ? const Info()
          : Info.fromJson(json['statistics'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$DataClassImplToJson(_$DataClassImpl instance) =>
    <String, dynamic>{
      'info': instance.info,
      'courses': instance.courses,
      'exams': instance.exams,
      'statistics': instance.statistics,
    };
