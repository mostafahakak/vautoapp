// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserRequestsStateImpl _$$UserRequestsStateImplFromJson(
        Map<String, dynamic> json) =>
    _$UserRequestsStateImpl(
      isSendAddMeterRequestSuccess:
          json['isSendAddMeterRequestSuccess'] as bool? ?? false,
      isLoadingSendRequest: json['isLoadingSendRequest'] as bool? ?? false,
      isLoadingCancelRequest: json['isLoadingCancelRequest'] as bool? ?? false,
      isCancelRequestSuccess: json['isCancelRequestSuccess'] as bool? ?? false,
      isGetAddMeterRequestsListSuccess:
          json['isGetAddMeterRequestsListSuccess'] as bool? ?? false,
      image: json['image'] as String? ?? '',
      error: json['error'] as String? ?? '',
      data: json['data'] == null
          ? const Data()
          : Data.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$UserRequestsStateImplToJson(
        _$UserRequestsStateImpl instance) =>
    <String, dynamic>{
      'isSendAddMeterRequestSuccess': instance.isSendAddMeterRequestSuccess,
      'isLoadingSendRequest': instance.isLoadingSendRequest,
      'isLoadingCancelRequest': instance.isLoadingCancelRequest,
      'isCancelRequestSuccess': instance.isCancelRequestSuccess,
      'isGetAddMeterRequestsListSuccess':
          instance.isGetAddMeterRequestsListSuccess,
      'image': instance.image,
      'error': instance.error,
      'data': instance.data,
    };
