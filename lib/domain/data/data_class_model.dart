import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:volvo/domain/data/course.dart';
import 'package:volvo/domain/data/exam.dart';
import 'package:volvo/domain/data/info.dart';

part 'data_class_model.freezed.dart';
part 'data_class_model.g.dart';

@freezed
class DataClass with _$DataClass {
  const factory DataClass({
    @Default(Info()) Info info,
    @Default([]) List<Course> courses,
    @Default([]) List<Exam> exams,
    @Default(Info()) Info statistics,
  }) = _DataClass;

  factory DataClass.fromJson(Map<String, dynamic> json) =>
      _$DataClassFromJson(json);
}
