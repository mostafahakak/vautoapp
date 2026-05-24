import 'package:volvo/business/settings/actions/settings_action.dart';
import 'package:volvo/business/settings/state.dart';

class ChangeThemeAction extends SettingsAction {
  final String theme;

  ChangeThemeAction(this.theme);

  @override
  SettingsState reduceSettings() {
    return settings.copyWith(theme: theme);
  }

  @override
  String toString() => '[SETTINGS] ChangeTheme: $theme';
}
