// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'data_class_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DataClass _$DataClassFromJson(Map<String, dynamic> json) {
  return _DataClass.fromJson(json);
}

/// @nodoc
mixin _$DataClass {
  Info get info => throw _privateConstructorUsedError;
  List<Course> get courses => throw _privateConstructorUsedError;
  List<Exam> get exams => throw _privateConstructorUsedError;
  Info get statistics => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $DataClassCopyWith<DataClass> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DataClassCopyWith<$Res> {
  factory $DataClassCopyWith(DataClass value, $Res Function(DataClass) then) =
      _$DataClassCopyWithImpl<$Res, DataClass>;
  @useResult
  $Res call(
      {Info info, List<Course> courses, List<Exam> exams, Info statistics});

  $InfoCopyWith<$Res> get info;
  $InfoCopyWith<$Res> get statistics;
}

/// @nodoc
class _$DataClassCopyWithImpl<$Res, $Val extends DataClass>
    implements $DataClassCopyWith<$Res> {
  _$DataClassCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? info = null,
    Object? courses = null,
    Object? exams = null,
    Object? statistics = null,
  }) {
    return _then(_value.copyWith(
      info: null == info
          ? _value.info
          : info // ignore: cast_nullable_to_non_nullable
              as Info,
      courses: null == courses
          ? _value.courses
          : courses // ignore: cast_nullable_to_non_nullable
              as List<Course>,
      exams: null == exams
          ? _value.exams
          : exams // ignore: cast_nullable_to_non_nullable
              as List<Exam>,
      statistics: null == statistics
          ? _value.statistics
          : statistics // ignore: cast_nullable_to_non_nullable
              as Info,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $InfoCopyWith<$Res> get info {
    return $InfoCopyWith<$Res>(_value.info, (value) {
      return _then(_value.copyWith(info: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $InfoCopyWith<$Res> get statistics {
    return $InfoCopyWith<$Res>(_value.statistics, (value) {
      return _then(_value.copyWith(statistics: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$DataClassImplCopyWith<$Res>
    implements $DataClassCopyWith<$Res> {
  factory _$$DataClassImplCopyWith(
          _$DataClassImpl value, $Res Function(_$DataClassImpl) then) =
      __$$DataClassImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {Info info, List<Course> courses, List<Exam> exams, Info statistics});

  @override
  $InfoCopyWith<$Res> get info;
  @override
  $InfoCopyWith<$Res> get statistics;
}

/// @nodoc
class __$$DataClassImplCopyWithImpl<$Res>
    extends _$DataClassCopyWithImpl<$Res, _$DataClassImpl>
    implements _$$DataClassImplCopyWith<$Res> {
  __$$DataClassImplCopyWithImpl(
      _$DataClassImpl _value, $Res Function(_$DataClassImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? info = null,
    Object? courses = null,
    Object? exams = null,
    Object? statistics = null,
  }) {
    return _then(_$DataClassImpl(
      info: null == info
          ? _value.info
          : info // ignore: cast_nullable_to_non_nullable
              as Info,
      courses: null == courses
          ? _value._courses
          : courses // ignore: cast_nullable_to_non_nullable
              as List<Course>,
      exams: null == exams
          ? _value._exams
          : exams // ignore: cast_nullable_to_non_nullable
              as List<Exam>,
      statistics: null == statistics
          ? _value.statistics
          : statistics // ignore: cast_nullable_to_non_nullable
              as Info,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DataClassImpl implements _DataClass {
  const _$DataClassImpl(
      {this.info = const Info(),
      final List<Course> courses = const [],
      final List<Exam> exams = const [],
      this.statistics = const Info()})
      : _courses = courses,
        _exams = exams;

  factory _$DataClassImpl.fromJson(Map<String, dynamic> json) =>
      _$$DataClassImplFromJson(json);

  @override
  @JsonKey()
  final Info info;
  final List<Course> _courses;
  @override
  @JsonKey()
  List<Course> get courses {
    if (_courses is EqualUnmodifiableListView) return _courses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_courses);
  }

  final List<Exam> _exams;
  @override
  @JsonKey()
  List<Exam> get exams {
    if (_exams is EqualUnmodifiableListView) return _exams;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_exams);
  }

  @override
  @JsonKey()
  final Info statistics;

  @override
  String toString() {
    return 'DataClass(info: $info, courses: $courses, exams: $exams, statistics: $statistics)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataClassImpl &&
            (identical(other.info, info) || other.info == info) &&
            const DeepCollectionEquality().equals(other._courses, _courses) &&
            const DeepCollectionEquality().equals(other._exams, _exams) &&
            (identical(other.statistics, statistics) ||
                other.statistics == statistics));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      info,
      const DeepCollectionEquality().hash(_courses),
      const DeepCollectionEquality().hash(_exams),
      statistics);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DataClassImplCopyWith<_$DataClassImpl> get copyWith =>
      __$$DataClassImplCopyWithImpl<_$DataClassImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DataClassImplToJson(
      this,
    );
  }
}

abstract class _DataClass implements DataClass {
  const factory _DataClass(
      {final Info info,
      final List<Course> courses,
      final List<Exam> exams,
      final Info statistics}) = _$DataClassImpl;

  factory _DataClass.fromJson(Map<String, dynamic> json) =
      _$DataClassImpl.fromJson;

  @override
  Info get info;
  @override
  List<Course> get courses;
  @override
  List<Exam> get exams;
  @override
  Info get statistics;
  @override
  @JsonKey(ignore: true)
  _$$DataClassImplCopyWith<_$DataClassImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
