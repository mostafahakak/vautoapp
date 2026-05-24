import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:volvo/domain/data/content.dart';

part 'session.freezed.dart';
part 'session.g.dart';

@freezed
class Session with _$Session {
  const factory Session({
    @Default('') @JsonKey(name: 'session_name') String name,
    @Default('') String degree,
    @Default('') @JsonKey(name: 'average_degree') String averageDegree,
    @Default('') String rank,
    @Default('') @JsonKey(name: 'start') String start,
    @Default('') @JsonKey(name: 'end') String end,
    @Default([]) List<Content> content,
  }) = _Session;

  factory Session.fromJson(Map<String, dynamic> json) =>
      _$SessionFromJson(json);
}
