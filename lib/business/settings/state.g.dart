// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SettingsStateImpl _$$SettingsStateImplFromJson(Map<String, dynamic> json) =>
    _$SettingsStateImpl(
      locale: json['locale'] as String? ?? 'en',
      theme: json['theme'] as String? ?? 'light',
      serverAppThemeDefault:
          json['serverAppThemeDefault'] as String? ?? 'light',
      serverUserCanChangeTheme:
          json['serverUserCanChangeTheme'] as bool? ?? true,
      versionNumber: json['versionNumber'] as String? ?? '',
      buildNumber: json['buildNumber'] as String? ?? '',
      homePageIndex: (json['homePageIndex'] as num?)?.toInt() ?? 1,
      homeCarouselHeading: json['homeCarouselHeading'] as String? ?? '',
    );

Map<String, dynamic> _$$SettingsStateImplToJson(_$SettingsStateImpl instance) =>
    <String, dynamic>{
      'locale': instance.locale,
      'theme': instance.theme,
      'serverAppThemeDefault': instance.serverAppThemeDefault,
      'serverUserCanChangeTheme': instance.serverUserCanChangeTheme,
      'versionNumber': instance.versionNumber,
      'buildNumber': instance.buildNumber,
      'homePageIndex': instance.homePageIndex,
      'homeCarouselHeading': instance.homeCarouselHeading,
    };
