import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:volvo/domain/data/session.dart';

part 'content.freezed.dart';
part 'content.g.dart';

@freezed
class Content with _$Content {
  const factory Content({
    @Default('') String name,
    @Default('') String buyAt,
    @Default('') String expireAt,
    @Default('') String via,
    @Default('') String type,
    @Default('') String degree,
    @Default('') String date,
    @Default('') @JsonKey(name: 'average_degree') String averageDegree,
    @Default('') String rank,
    @Default(0) num views,
    @Default([]) List<Session> sessions,
  }) = _Content;

  factory Content.fromJson(Map<String, dynamic> json) =>
      _$ContentFromJson(json);
}
