import 'package:freezed_annotation/freezed_annotation.dart';

part 'state.freezed.dart';
part 'state.g.dart';

@freezed
class SettingsState with _$SettingsState {
  const factory SettingsState({
    @Default('en') String locale,
    /// light | dark | system — user preference when the server allows changes.
    @Default('light') String theme,
    @Default('light') String serverAppThemeDefault,
    @Default(true) bool serverUserCanChangeTheme,
    @Default('') String versionNumber,
    @Default('') String buildNumber,
    // @Default(SizeConfig()) @JsonKey(ignore: true) SizeConfig size,
    @Default(true) @JsonKey(ignore: true) bool connected,
    @Default(1) int homePageIndex,
    /// Section title above home promo carousel (from site_contact_settings).
    @Default('') String homeCarouselHeading,
  }) = _SettingsState;

  factory SettingsState.fromJson(Map<String, dynamic> json) =>
      _$SettingsStateFromJson(json);
}
