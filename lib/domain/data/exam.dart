import 'package:freezed_annotation/freezed_annotation.dart';

part 'exam.freezed.dart';
part 'exam.g.dart';

@freezed
class Exam with _$Exam {
  const factory Exam({
    @Default('') String name,
    @Default('') String type,
    @Default(0) num views,
    @Default('') String date,
    @Default('') String averageDegree,
    @Default('') String status,
    @Default('') String rank,
    @Default('') String degree,
  }) = _Exam;

  factory Exam.fromJson(Map<String, dynamic> json) => _$ExamFromJson(json);
}
