import 'package:volvo/business/base/hooks.dart';

String useCurrentLocale() =>
    useSelector<String>((state) => state.settings.locale);

String useCurrentTheme() =>
    useSelector<String>((state) => state.settings.theme);

// SizeConfig useCurrentSize() =>
//     useSelector<SizeConfig>((state) => state.settings.size);

bool useIsConnected() => useSelector<bool>((state) => state.settings.connected);

bool useIsEn() => useSelector((state) {
      if (state.settings.locale == "en") {
        return true;
      } else {
        return false;
      }
    });

String useCurrentVersionNumber() =>
    useSelector((state) => state.settings.versionNumber);

String useCurrentBuildNumber() =>
    useSelector((state) => state.settings.buildNumber);

int useHomePageIndex() => useSelector((state) => state.settings.homePageIndex);
