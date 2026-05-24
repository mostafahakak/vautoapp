import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:volvo/domain/data/data_class_model.dart';

part 'send_parent_params.freezed.dart';
part 'send_parent_params.g.dart';

@freezed
class SendParentParams with _$SendParentParams {
  const factory SendParentParams({
    // ignore: invalid_annotation_target
    @Default('') @JsonKey(name: 'parent_id') String parentId,
  }) = _SendParentParams;

  factory SendParentParams.fromJson(Map<String, dynamic> json) =>
      _$SendParentParamsFromJson(json);
}
