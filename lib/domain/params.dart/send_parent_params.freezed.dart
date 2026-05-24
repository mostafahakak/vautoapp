// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'send_parent_params.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SendParentParams _$SendParentParamsFromJson(Map<String, dynamic> json) {
  return _SendParentParams.fromJson(json);
}

/// @nodoc
mixin _$SendParentParams {
// ignore: invalid_annotation_target
  @JsonKey(name: 'parent_id')
  String get parentId => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SendParentParamsCopyWith<SendParentParams> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SendParentParamsCopyWith<$Res> {
  factory $SendParentParamsCopyWith(
          SendParentParams value, $Res Function(SendParentParams) then) =
      _$SendParentParamsCopyWithImpl<$Res, SendParentParams>;
  @useResult
  $Res call({@JsonKey(name: 'parent_id') String parentId});
}

/// @nodoc
class _$SendParentParamsCopyWithImpl<$Res, $Val extends SendParentParams>
    implements $SendParentParamsCopyWith<$Res> {
  _$SendParentParamsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? parentId = null,
  }) {
    return _then(_value.copyWith(
      parentId: null == parentId
          ? _value.parentId
          : parentId // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SendParentParamsImplCopyWith<$Res>
    implements $SendParentParamsCopyWith<$Res> {
  factory _$$SendParentParamsImplCopyWith(_$SendParentParamsImpl value,
          $Res Function(_$SendParentParamsImpl) then) =
      __$$SendParentParamsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({@JsonKey(name: 'parent_id') String parentId});
}

/// @nodoc
class __$$SendParentParamsImplCopyWithImpl<$Res>
    extends _$SendParentParamsCopyWithImpl<$Res, _$SendParentParamsImpl>
    implements _$$SendParentParamsImplCopyWith<$Res> {
  __$$SendParentParamsImplCopyWithImpl(_$SendParentParamsImpl _value,
      $Res Function(_$SendParentParamsImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? parentId = null,
  }) {
    return _then(_$SendParentParamsImpl(
      parentId: null == parentId
          ? _value.parentId
          : parentId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SendParentParamsImpl implements _SendParentParams {
  const _$SendParentParamsImpl(
      {@JsonKey(name: 'parent_id') this.parentId = ''});

  factory _$SendParentParamsImpl.fromJson(Map<String, dynamic> json) =>
      _$$SendParentParamsImplFromJson(json);

// ignore: invalid_annotation_target
  @override
  @JsonKey(name: 'parent_id')
  final String parentId;

  @override
  String toString() {
    return 'SendParentParams(parentId: $parentId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SendParentParamsImpl &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, parentId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SendParentParamsImplCopyWith<_$SendParentParamsImpl> get copyWith =>
      __$$SendParentParamsImplCopyWithImpl<_$SendParentParamsImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SendParentParamsImplToJson(
      this,
    );
  }
}

abstract class _SendParentParams implements SendParentParams {
  const factory _SendParentParams(
          {@JsonKey(name: 'parent_id') final String parentId}) =
      _$SendParentParamsImpl;

  factory _SendParentParams.fromJson(Map<String, dynamic> json) =
      _$SendParentParamsImpl.fromJson;

  @override // ignore: invalid_annotation_target
  @JsonKey(name: 'parent_id')
  String get parentId;
  @override
  @JsonKey(ignore: true)
  _$$SendParentParamsImplCopyWith<_$SendParentParamsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
