import 'dart:io' show Platform;

import 'package:async_redux/async_redux.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:volvo/business/base/configure_store.dart';
import 'package:volvo/business/base/store.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/data/services/fcm_service.dart';
import 'package:volvo/firebase_options.dart';
import 'package:volvo/ui/app.dart';

final navigatorKey = GlobalKey<NavigatorState>();

/// iOS configures Firebase in AppDelegate before the APNs token arrives.
/// A second [Firebase.initializeApp] throws duplicate-app; that is success.
Future<void> ensureFirebaseInitialized() async {
  if (!kFirebaseStorageEnabled || Firebase.apps.isNotEmpty) return;
  try {
    if (kIsWeb) {
      debugPrint('Firebase: web not configured.');
    } else if (Platform.isAndroid) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.android);
    } else if (Platform.isIOS) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.ios);
    }
  } catch (e, st) {
    debugPrint('Firebase.initializeApp failed: $e\n$st');
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await ensureFirebaseInitialized();
}

main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Android: google-services.json. iOS: AppDelegate configures from
  // GoogleService-Info.plist first; this fills in only if that did not run.
  await ensureFirebaseInitialized();
  if (kFirebaseStorageEnabled && !kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }
  configureDependencies();

  var store = await configureStore();
  locator.registerLazySingleton(() => store);
  NavigateAction.setNavigatorKey(navigatorKey);

  if (kFirebaseStorageEnabled && !kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    await FcmService.init();
  }

  Platform.isIOS
      ? SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: Colors.black, // status bar color
            statusBarIconBrightness: Brightness.dark, // status bar icon color
          ),
        )
      : null;
  // runApp(DevicePreview(
  //     enabled: true, builder: (context) => volvoStoreProvider(volvo())));

  runApp(const VolvoStoreProvider(Volvo()));
}
