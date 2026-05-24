import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/business/base/base_action.dart';
import 'package:volvo/business/settings/state.dart';

abstract class SettingsAction extends BaseAction {
  SettingsState reduceSettings();

  @override
  AppState reduce() {
    SettingsState settings = reduceSettings();
    return state.copyWith(settings: settings);
  }
}
