import 'package:freezed_annotation/freezed_annotation.dart';

part 'info.freezed.dart';
part 'info.g.dart';

@freezed
class Info with _$Info {
  const factory Info({
    @Default('') String name,
    @Default('') String school,
    @Default('') @JsonKey(name: 'student_mobile') String studentMobile,
    @Default('') @JsonKey(name: 'parent_mobile1') String parentMobile1,
    @Default('') @JsonKey(name: 'parent_mobile2') String parentMobile2,
    @Default('') @JsonKey(name: 'profile_img') String profileImg,
    dynamic stage,
    @Default('') String area,
  }) = _Info;

  factory Info.fromJson(Map<String, dynamic> json) => _$InfoFromJson(json);
}
