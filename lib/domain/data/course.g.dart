// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'course.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CourseImpl _$$CourseImplFromJson(Map<String, dynamic> json) => _$CourseImpl(
      name: json['name'] as String? ?? '',
      buyAt: json['buy_at'] as String? ?? '',
      expireAt: json['expire_at'] as String? ?? '',
      via: json['via'] as String? ?? '',
      sessions: (json['sessions'] as List<dynamic>?)
              ?.map((e) => Session.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$CourseImplToJson(_$CourseImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'buy_at': instance.buyAt,
      'expire_at': instance.expireAt,
      'via': instance.via,
      'sessions': instance.sessions,
    };
