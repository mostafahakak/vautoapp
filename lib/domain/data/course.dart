import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:volvo/domain/data/session.dart';

part 'course.freezed.dart';
part 'course.g.dart';

@freezed
class Course with _$Course {
  const factory Course({
    @Default('') String name,
    @Default('') @JsonKey(name: 'buy_at') String buyAt,
    @Default('') @JsonKey(name: 'expire_at') String expireAt,
    @Default('') String via,
    @Default([]) List<Session> sessions,
  }) = _Course;

  factory Course.fromJson(Map<String, dynamic> json) => _$CourseFromJson(json);
}
