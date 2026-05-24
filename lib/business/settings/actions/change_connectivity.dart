import 'package:volvo/business/settings/state.dart';

import 'settings_action.dart';

class ChangeConnectivityAction extends SettingsAction {
  final bool connected;

  ChangeConnectivityAction(this.connected);

  @override
  SettingsState reduceSettings() {
    return settings.copyWith(connected: connected);
  }

  @override
  String toString() => '[SETTINGS] ChangeConnectivity: $connected';
}
