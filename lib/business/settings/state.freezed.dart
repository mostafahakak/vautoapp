// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SettingsState _$SettingsStateFromJson(Map<String, dynamic> json) {
  return _SettingsState.fromJson(json);
}

/// @nodoc
mixin _$SettingsState {
  String get locale => throw _privateConstructorUsedError;

  /// light | dark | system — user preference when the server allows changes.
  String get theme => throw _privateConstructorUsedError;
  String get serverAppThemeDefault => throw _privateConstructorUsedError;
  bool get serverUserCanChangeTheme => throw _privateConstructorUsedError;
  String get versionNumber => throw _privateConstructorUsedError;
  String get buildNumber =>
      throw _privateConstructorUsedError; // @Default(SizeConfig()) @JsonKey(ignore: true) SizeConfig size,
  @JsonKey(ignore: true)
  bool get connected => throw _privateConstructorUsedError;
  int get homePageIndex => throw _privateConstructorUsedError;

  /// Section title above home promo carousel (from site_contact_settings).
  String get homeCarouselHeading => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SettingsStateCopyWith<SettingsState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SettingsStateCopyWith<$Res> {
  factory $SettingsStateCopyWith(
          SettingsState value, $Res Function(SettingsState) then) =
      _$SettingsStateCopyWithImpl<$Res, SettingsState>;
  @useResult
  $Res call(
      {String locale,
      String theme,
      String serverAppThemeDefault,
      bool serverUserCanChangeTheme,
      String versionNumber,
      String buildNumber,
      @JsonKey(ignore: true) bool connected,
      int homePageIndex,
      String homeCarouselHeading});
}

/// @nodoc
class _$SettingsStateCopyWithImpl<$Res, $Val extends SettingsState>
    implements $SettingsStateCopyWith<$Res> {
  _$SettingsStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? locale = null,
    Object? theme = null,
    Object? serverAppThemeDefault = null,
    Object? serverUserCanChangeTheme = null,
    Object? versionNumber = null,
    Object? buildNumber = null,
    Object? connected = null,
    Object? homePageIndex = null,
    Object? homeCarouselHeading = null,
  }) {
    return _then(_value.copyWith(
      locale: null == locale
          ? _value.locale
          : locale // ignore: cast_nullable_to_non_nullable
              as String,
      theme: null == theme
          ? _value.theme
          : theme // ignore: cast_nullable_to_non_nullable
              as String,
      serverAppThemeDefault: null == serverAppThemeDefault
          ? _value.serverAppThemeDefault
          : serverAppThemeDefault // ignore: cast_nullable_to_non_nullable
              as String,
      serverUserCanChangeTheme: null == serverUserCanChangeTheme
          ? _value.serverUserCanChangeTheme
          : serverUserCanChangeTheme // ignore: cast_nullable_to_non_nullable
              as bool,
      versionNumber: null == versionNumber
          ? _value.versionNumber
          : versionNumber // ignore: cast_nullable_to_non_nullable
              as String,
      buildNumber: null == buildNumber
          ? _value.buildNumber
          : buildNumber // ignore: cast_nullable_to_non_nullable
              as String,
      connected: null == connected
          ? _value.connected
          : connected // ignore: cast_nullable_to_non_nullable
              as bool,
      homePageIndex: null == homePageIndex
          ? _value.homePageIndex
          : homePageIndex // ignore: cast_nullable_to_non_nullable
              as int,
      homeCarouselHeading: null == homeCarouselHeading
          ? _value.homeCarouselHeading
          : homeCarouselHeading // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SettingsStateImplCopyWith<$Res>
    implements $SettingsStateCopyWith<$Res> {
  factory _$$SettingsStateImplCopyWith(
          _$SettingsStateImpl value, $Res Function(_$SettingsStateImpl) then) =
      __$$SettingsStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String locale,
      String theme,
      String serverAppThemeDefault,
      bool serverUserCanChangeTheme,
      String versionNumber,
      String buildNumber,
      @JsonKey(ignore: true) bool connected,
      int homePageIndex,
      String homeCarouselHeading});
}

/// @nodoc
class __$$SettingsStateImplCopyWithImpl<$Res>
    extends _$SettingsStateCopyWithImpl<$Res, _$SettingsStateImpl>
    implements _$$SettingsStateImplCopyWith<$Res> {
  __$$SettingsStateImplCopyWithImpl(
      _$SettingsStateImpl _value, $Res Function(_$SettingsStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? locale = null,
    Object? theme = null,
    Object? serverAppThemeDefault = null,
    Object? serverUserCanChangeTheme = null,
    Object? versionNumber = null,
    Object? buildNumber = null,
    Object? connected = null,
    Object? homePageIndex = null,
    Object? homeCarouselHeading = null,
  }) {
    return _then(_$SettingsStateImpl(
      locale: null == locale
          ? _value.locale
          : locale // ignore: cast_nullable_to_non_nullable
              as String,
      theme: null == theme
          ? _value.theme
          : theme // ignore: cast_nullable_to_non_nullable
              as String,
      serverAppThemeDefault: null == serverAppThemeDefault
          ? _value.serverAppThemeDefault
          : serverAppThemeDefault // ignore: cast_nullable_to_non_nullable
              as String,
      serverUserCanChangeTheme: null == serverUserCanChangeTheme
          ? _value.serverUserCanChangeTheme
          : serverUserCanChangeTheme // ignore: cast_nullable_to_non_nullable
              as bool,
      versionNumber: null == versionNumber
          ? _value.versionNumber
          : versionNumber // ignore: cast_nullable_to_non_nullable
              as String,
      buildNumber: null == buildNumber
          ? _value.buildNumber
          : buildNumber // ignore: cast_nullable_to_non_nullable
              as String,
      connected: null == connected
          ? _value.connected
          : connected // ignore: cast_nullable_to_non_nullable
              as bool,
      homePageIndex: null == homePageIndex
          ? _value.homePageIndex
          : homePageIndex // ignore: cast_nullable_to_non_nullable
              as int,
      homeCarouselHeading: null == homeCarouselHeading
          ? _value.homeCarouselHeading
          : homeCarouselHeading // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SettingsStateImpl implements _SettingsState {
  const _$SettingsStateImpl(
      {this.locale = 'en',
      this.theme = 'light',
      this.serverAppThemeDefault = 'light',
      this.serverUserCanChangeTheme = true,
      this.versionNumber = '',
      this.buildNumber = '',
      @JsonKey(ignore: true) this.connected = true,
      this.homePageIndex = 1,
      this.homeCarouselHeading = ''});

  factory _$SettingsStateImpl.fromJson(Map<String, dynamic> json) =>
      _$$SettingsStateImplFromJson(json);

  @override
  @JsonKey()
  final String locale;

  /// light | dark | system — user preference when the server allows changes.
  @override
  @JsonKey()
  final String theme;
  @override
  @JsonKey()
  final String serverAppThemeDefault;
  @override
  @JsonKey()
  final bool serverUserCanChangeTheme;
  @override
  @JsonKey()
  final String versionNumber;
  @override
  @JsonKey()
  final String buildNumber;
// @Default(SizeConfig()) @JsonKey(ignore: true) SizeConfig size,
  @override
  @JsonKey(ignore: true)
  final bool connected;
  @override
  @JsonKey()
  final int homePageIndex;

  /// Section title above home promo carousel (from site_contact_settings).
  @override
  @JsonKey()
  final String homeCarouselHeading;

  @override
  String toString() {
    return 'SettingsState(locale: $locale, theme: $theme, serverAppThemeDefault: $serverAppThemeDefault, serverUserCanChangeTheme: $serverUserCanChangeTheme, versionNumber: $versionNumber, buildNumber: $buildNumber, connected: $connected, homePageIndex: $homePageIndex, homeCarouselHeading: $homeCarouselHeading)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SettingsStateImpl &&
            (identical(other.locale, locale) || other.locale == locale) &&
            (identical(other.theme, theme) || other.theme == theme) &&
            (identical(other.serverAppThemeDefault, serverAppThemeDefault) ||
                other.serverAppThemeDefault == serverAppThemeDefault) &&
            (identical(
                    other.serverUserCanChangeTheme, serverUserCanChangeTheme) ||
                other.serverUserCanChangeTheme == serverUserCanChangeTheme) &&
            (identical(other.versionNumber, versionNumber) ||
                other.versionNumber == versionNumber) &&
            (identical(other.buildNumber, buildNumber) ||
                other.buildNumber == buildNumber) &&
            (identical(other.connected, connected) ||
                other.connected == connected) &&
            (identical(other.homePageIndex, homePageIndex) ||
                other.homePageIndex == homePageIndex) &&
            (identical(other.homeCarouselHeading, homeCarouselHeading) ||
                other.homeCarouselHeading == homeCarouselHeading));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      locale,
      theme,
      serverAppThemeDefault,
      serverUserCanChangeTheme,
      versionNumber,
      buildNumber,
      connected,
      homePageIndex,
      homeCarouselHeading);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SettingsStateImplCopyWith<_$SettingsStateImpl> get copyWith =>
      __$$SettingsStateImplCopyWithImpl<_$SettingsStateImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SettingsStateImplToJson(
      this,
    );
  }
}

abstract class _SettingsState implements SettingsState {
  const factory _SettingsState(
      {final String locale,
      final String theme,
      final String serverAppThemeDefault,
      final bool serverUserCanChangeTheme,
      final String versionNumber,
      final String buildNumber,
      @JsonKey(ignore: true) final bool connected,
      final int homePageIndex,
      final String homeCarouselHeading}) = _$SettingsStateImpl;

  factory _SettingsState.fromJson(Map<String, dynamic> json) =
      _$SettingsStateImpl.fromJson;

  @override
  String get locale;
  @override

  /// light | dark | system — user preference when the server allows changes.
  String get theme;
  @override
  String get serverAppThemeDefault;
  @override
  bool get serverUserCanChangeTheme;
  @override
  String get versionNumber;
  @override
  String get buildNumber;
  @override // @Default(SizeConfig()) @JsonKey(ignore: true) SizeConfig size,
  @JsonKey(ignore: true)
  bool get connected;
  @override
  int get homePageIndex;
  @override

  /// Section title above home promo carousel (from site_contact_settings).
  String get homeCarouselHeading;
  @override
  @JsonKey(ignore: true)
  _$$SettingsStateImplCopyWith<_$SettingsStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
