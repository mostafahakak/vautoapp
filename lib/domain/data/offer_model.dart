import 'package:freezed_annotation/freezed_annotation.dart';

part 'offer_model.freezed.dart';
part 'offer_model.g.dart';

@freezed
class OfferModel with _$OfferModel {
  const factory OfferModel({
    @Default('') String name,
    @Default('') String priceAfter,
    @Default('') String priceBefore,
    @Default(0) int discount,
    @Default('') String about,
    @Default('') String image,
    @Default([]) List<String> compatibleWith,
    @Default([]) List<String> gallery,
    @Default('') String videoUrl,
  }) = _OfferModel;

  factory OfferModel.fromJson(Map<String, dynamic> json) =>
      _$OfferModelFromJson(json);
}
