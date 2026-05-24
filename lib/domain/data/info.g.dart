// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$InfoImpl _$$InfoImplFromJson(Map<String, dynamic> json) => _$InfoImpl(
      name: json['name'] as String? ?? '',
      school: json['school'] as String? ?? '',
      studentMobile: json['student_mobile'] as String? ?? '',
      parentMobile1: json['parent_mobile1'] as String? ?? '',
      parentMobile2: json['parent_mobile2'] as String? ?? '',
      profileImg: json['profile_img'] as String? ?? '',
      stage: json['stage'],
      area: json['area'] as String? ?? '',
    );

Map<String, dynamic> _$$InfoImplToJson(_$InfoImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'school': instance.school,
      'student_mobile': instance.studentMobile,
      'parent_mobile1': instance.parentMobile1,
      'parent_mobile2': instance.parentMobile2,
      'profile_img': instance.profileImg,
      'stage': instance.stage,
      'area': instance.area,
    };
