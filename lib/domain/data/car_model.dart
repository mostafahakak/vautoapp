import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:volvo/domain/data/session.dart';

part 'car_model.freezed.dart';
part 'car_model.g.dart';

@freezed
class CarModel with _$CarModel {
  const factory CarModel({
    @Default('') String name,
    @Default('') String model,
    @Default('') String price,
    @Default('') String about,
    @Default('') String image,
    @Default([]) List<String> images,
    @Default([]) List<String> carAspects,
  }) = _CarModel;

  factory CarModel.fromJson(Map<String, dynamic> json) =>
      _$CarModelFromJson(json);
}
