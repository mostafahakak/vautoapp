import 'dart:io' show Platform;
import 'dart:ui' as ui;

import 'package:async_redux/async_redux.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/loyalty/loyalty_theme_pack.dart';
import 'package:volvo/business/settings/actions/fetch_remote_app_config_action.dart';
import 'package:volvo/business/settings/app_theme_mode.dart';
import 'package:volvo/business/settings/selectors.dart';
import 'package:volvo/data/services/fcm_resume_sync.dart';
import 'package:volvo/data/services/fcm_service.dart';
import 'package:volvo/firebase_options.dart';
import 'package:volvo/main.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/routes.dart';
import 'package:volvo/ui/config/theme.dart';
import 'package:volvo/ui/config/ui.dart';
// import 'package:overlay_support/overlay_support.dart';

class Volvo extends StatelessWidget {
  const Volvo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return FlutterSizer(
        builder: (context, orientation, screenType) => LocalizedApp());
  }
}

class LocalizedApp extends HookWidget {
  const LocalizedApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final localeCode = useCurrentLocale();

    useEffect(() {
      dispatch(FetchRemoteAppConfigAction());
      return null;
    }, const []);
    final flutterLocale = localeCode == 'ar'
        ? const Locale('ar', 'EG')
        : const Locale('en', 'US');
    final settings = useSelector((s) => s.settings);
    final isLoggedIn = useSelector((s) => s.auth.isLoggedIn);
    final loyaltyPack = useSelector((s) => s.auth.loyaltyThemePack);

    useEffect(() {
      LoyaltyThemeBridge.sync(loyaltyPack);
      return null;
    }, [loyaltyPack]);

    useEffect(() {
      if (!kFirebaseStorageEnabled || kIsWeb) return null;
      if (!Platform.isAndroid && !Platform.isIOS) return null;
      if (isLoggedIn) {
        FcmService.syncTokenToBackend();
      }
      return null;
    }, [isLoggedIn]);

    return FcmResumeSync(
      child: MaterialApp(
      key: const ValueKey<String>('volvo_app'),
      locale: flutterLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('ar', 'EG'),
      ],
      useInheritedMediaQuery: true,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: themeModeForSettings(settings),
      title: 'V-Auto',
      builder: (BuildContext context, Widget? child) {
        Intl.defaultLocale = localeCode == 'ar' ? 'ar' : 'en';
        final textDirection =
            localeCode == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr;

        return Directionality(
          textDirection: textDirection,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
            child: UserExceptionDialog<AppState>(
              onShowUserExceptionDialog: onShowUserExceptionDialog,
              child: SafeArea(
                top: false,
                left: true,
                right: true,
                bottom: true,
                child: child!,
              ),
            ),
          ),
        );
      },
      navigatorKey: navigatorKey,
      routes: Routes.routes,
      initialRoute: '/splash',
    ),
    );
  }
}

onShowUserExceptionDialog(
  BuildContext context,
  UserException userException,
  _,
) {
  if (userException.cause == 'success') {
    // UI.successToast(
    //   title: translate(context, 'Success'),
    //   message: userException.msg,
    // );
  } else {
    UI.showCustomDialog(navigatorKey.currentState!.context,
        child: Text(
          userException.msg ?? " ",
        ));

    // ArtSweetAlert.show(
    //     context: navigatorKey.currentState!.context,
    //     artDialogArgs: ArtDialogArgs(
    //         confirmButtonColor: primaryColor,
    //         type: ArtSweetAlertType.danger,
    //         title: translate(context, "Oops..."),
    //         text: userException.msg ?? "There is a problem :("));
  }
}
