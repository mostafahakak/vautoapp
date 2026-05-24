// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Session _$SessionFromJson(Map<String, dynamic> json) {
  return _Session.fromJson(json);
}

/// @nodoc
mixin _$Session {
  @JsonKey(name: 'session_name')
  String get name => throw _privateConstructorUsedError;
  String get degree => throw _privateConstructorUsedError;
  @JsonKey(name: 'average_degree')
  String get averageDegree => throw _privateConstructorUsedError;
  String get rank => throw _privateConstructorUsedError;
  @JsonKey(name: 'start')
  String get start => throw _privateConstructorUsedError;
  @JsonKey(name: 'end')
  String get end => throw _privateConstructorUsedError;
  List<Content> get content => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SessionCopyWith<Session> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SessionCopyWith<$Res> {
  factory $SessionCopyWith(Session value, $Res Function(Session) then) =
      _$SessionCopyWithImpl<$Res, Session>;
  @useResult
  $Res call(
      {@JsonKey(name: 'session_name') String name,
      String degree,
      @JsonKey(name: 'average_degree') String averageDegree,
      String rank,
      @JsonKey(name: 'start') String start,
      @JsonKey(name: 'end') String end,
      List<Content> content});
}

/// @nodoc
class _$SessionCopyWithImpl<$Res, $Val extends Session>
    implements $SessionCopyWith<$Res> {
  _$SessionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? degree = null,
    Object? averageDegree = null,
    Object? rank = null,
    Object? start = null,
    Object? end = null,
    Object? content = null,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      degree: null == degree
          ? _value.degree
          : degree // ignore: cast_nullable_to_non_nullable
              as String,
      averageDegree: null == averageDegree
          ? _value.averageDegree
          : averageDegree // ignore: cast_nullable_to_non_nullable
              as String,
      rank: null == rank
          ? _value.rank
          : rank // ignore: cast_nullable_to_non_nullable
              as String,
      start: null == start
          ? _value.start
          : start // ignore: cast_nullable_to_non_nullable
              as String,
      end: null == end
          ? _value.end
          : end // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as List<Content>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SessionImplCopyWith<$Res> implements $SessionCopyWith<$Res> {
  factory _$$SessionImplCopyWith(
          _$SessionImpl value, $Res Function(_$SessionImpl) then) =
      __$$SessionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'session_name') String name,
      String degree,
      @JsonKey(name: 'average_degree') String averageDegree,
      String rank,
      @JsonKey(name: 'start') String start,
      @JsonKey(name: 'end') String end,
      List<Content> content});
}

/// @nodoc
class __$$SessionImplCopyWithImpl<$Res>
    extends _$SessionCopyWithImpl<$Res, _$SessionImpl>
    implements _$$SessionImplCopyWith<$Res> {
  __$$SessionImplCopyWithImpl(
      _$SessionImpl _value, $Res Function(_$SessionImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? degree = null,
    Object? averageDegree = null,
    Object? rank = null,
    Object? start = null,
    Object? end = null,
    Object? content = null,
  }) {
    return _then(_$SessionImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      degree: null == degree
          ? _value.degree
          : degree // ignore: cast_nullable_to_non_nullable
              as String,
      averageDegree: null == averageDegree
          ? _value.averageDegree
          : averageDegree // ignore: cast_nullable_to_non_nullable
              as String,
      rank: null == rank
          ? _value.rank
          : rank // ignore: cast_nullable_to_non_nullable
              as String,
      start: null == start
          ? _value.start
          : start // ignore: cast_nullable_to_non_nullable
              as String,
      end: null == end
          ? _value.end
          : end // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _value._content
          : content // ignore: cast_nullable_to_non_nullable
              as List<Content>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SessionImpl implements _Session {
  const _$SessionImpl(
      {@JsonKey(name: 'session_name') this.name = '',
      this.degree = '',
      @JsonKey(name: 'average_degree') this.averageDegree = '',
      this.rank = '',
      @JsonKey(name: 'start') this.start = '',
      @JsonKey(name: 'end') this.end = '',
      final List<Content> content = const []})
      : _content = content;

  factory _$SessionImpl.fromJson(Map<String, dynamic> json) =>
      _$$SessionImplFromJson(json);

  @override
  @JsonKey(name: 'session_name')
  final String name;
  @override
  @JsonKey()
  final String degree;
  @override
  @JsonKey(name: 'average_degree')
  final String averageDegree;
  @override
  @JsonKey()
  final String rank;
  @override
  @JsonKey(name: 'start')
  final String start;
  @override
  @JsonKey(name: 'end')
  final String end;
  final List<Content> _content;
  @override
  @JsonKey()
  List<Content> get content {
    if (_content is EqualUnmodifiableListView) return _content;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_content);
  }

  @override
  String toString() {
    return 'Session(name: $name, degree: $degree, averageDegree: $averageDegree, rank: $rank, start: $start, end: $end, content: $content)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SessionImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.degree, degree) || other.degree == degree) &&
            (identical(other.averageDegree, averageDegree) ||
                other.averageDegree == averageDegree) &&
            (identical(other.rank, rank) || other.rank == rank) &&
            (identical(other.start, start) || other.start == start) &&
            (identical(other.end, end) || other.end == end) &&
            const DeepCollectionEquality().equals(other._content, _content));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, name, degree, averageDegree,
      rank, start, end, const DeepCollectionEquality().hash(_content));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SessionImplCopyWith<_$SessionImpl> get copyWith =>
      __$$SessionImplCopyWithImpl<_$SessionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SessionImplToJson(
      this,
    );
  }
}

abstract class _Session implements Session {
  const factory _Session(
      {@JsonKey(name: 'session_name') final String name,
      final String degree,
      @JsonKey(name: 'average_degree') final String averageDegree,
      final String rank,
      @JsonKey(name: 'start') final String start,
      @JsonKey(name: 'end') final String end,
      final List<Content> content}) = _$SessionImpl;

  factory _Session.fromJson(Map<String, dynamic> json) = _$SessionImpl.fromJson;

  @override
  @JsonKey(name: 'session_name')
  String get name;
  @override
  String get degree;
  @override
  @JsonKey(name: 'average_degree')
  String get averageDegree;
  @override
  String get rank;
  @override
  @JsonKey(name: 'start')
  String get start;
  @override
  @JsonKey(name: 'end')
  String get end;
  @override
  List<Content> get content;
  @override
  @JsonKey(ignore: true)
  _$$SessionImplCopyWith<_$SessionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
