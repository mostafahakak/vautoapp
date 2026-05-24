import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/business/base/base_action.dart';
import 'package:volvo/business/settings/actions/settings_action.dart';
import 'package:volvo/business/settings/state.dart';

class ChangeVersionNumberAction extends SettingsAction {
  final String versionNumber;
  final String buildNumber;

  ChangeVersionNumberAction(this.versionNumber, this.buildNumber);

  @override
  SettingsState reduceSettings() {
    return settings.copyWith(
        versionNumber: versionNumber, buildNumber: buildNumber);
  }

  @override
  String toString() =>
      '[SETTINGS] ChangeVersionNumber: $versionNumber Build Number :$buildNumber';
}
