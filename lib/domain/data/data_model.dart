import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:volvo/domain/data/data_class_model.dart';

part 'data_model.freezed.dart';
part 'data_model.g.dart';

@freezed
class Data with _$Data {
  const factory Data({
    @Default(DataClass()) DataClass data,
    @Default(false) bool status,
  }) = _Data;

  factory Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);
}
