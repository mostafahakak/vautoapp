// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'car_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CarModelImpl _$$CarModelImplFromJson(Map<String, dynamic> json) =>
    _$CarModelImpl(
      name: json['name'] as String? ?? '',
      model: json['model'] as String? ?? '',
      price: json['price'] as String? ?? '',
      about: json['about'] as String? ?? '',
      image: json['image'] as String? ?? '',
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      carAspects: (json['carAspects'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$CarModelImplToJson(_$CarModelImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'model': instance.model,
      'price': instance.price,
      'about': instance.about,
      'image': instance.image,
      'images': instance.images,
      'carAspects': instance.carAspects,
    };
