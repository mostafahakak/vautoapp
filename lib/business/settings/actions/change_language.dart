import 'package:volvo/business/settings/state.dart';

import 'settings_action.dart';

class ChangeLanguageAction extends SettingsAction {
  final String locale;

  ChangeLanguageAction(this.locale);

  @override
  SettingsState reduceSettings() {
    return settings.copyWith(locale: locale);
  }

  @override
  void after() {
    // dispatch(GetLookupsAction());
    // dispatch(GetAboutUsAndContactInfoAction());
    super.after();
  }

  @override
  String toString() => '[SETTINGS] ChangeLanguage: $locale';
}
