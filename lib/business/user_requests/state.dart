import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:volvo/domain/data/data_model.dart';

part 'state.freezed.dart';
part 'state.g.dart';

@freezed
class UserRequestsState with _$UserRequestsState {
  const factory UserRequestsState({
    @Default(false) @JsonKey(ignore: true) bool isLoadingSendAddMeterRequest,
    @Default(false) bool isSendAddMeterRequestSuccess,
    @Default(false) bool isLoadingSendRequest,
    @Default(false) bool isLoadingCancelRequest,
    @Default(false) bool isCancelRequestSuccess,
    @Default(false) bool isGetAddMeterRequestsListSuccess,
    @Default('') String image,
    @Default('') String error,
    @Default(Data()) Data data,
  }) = _UserRequestsState;

  factory UserRequestsState.fromJson(Map<String, dynamic> json) =>
      _$UserRequestsStateFromJson(json);
}
