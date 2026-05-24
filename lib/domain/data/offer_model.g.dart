// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offer_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$OfferModelImpl _$$OfferModelImplFromJson(Map<String, dynamic> json) =>
    _$OfferModelImpl(
      name: json['name'] as String? ?? '',
      priceAfter: json['priceAfter'] as String? ?? '',
      priceBefore: json['priceBefore'] as String? ?? '',
      discount: (json['discount'] as num?)?.toInt() ?? 0,
      about: json['about'] as String? ?? '',
      image: json['image'] as String? ?? '',
      compatibleWith: (json['compatibleWith'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      gallery: (json['gallery'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      videoUrl: json['videoUrl'] as String? ?? '',
    );

Map<String, dynamic> _$$OfferModelImplToJson(_$OfferModelImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'priceAfter': instance.priceAfter,
      'priceBefore': instance.priceBefore,
      'discount': instance.discount,
      'about': instance.about,
      'image': instance.image,
      'compatibleWith': instance.compatibleWith,
      'gallery': instance.gallery,
      'videoUrl': instance.videoUrl,
    };
