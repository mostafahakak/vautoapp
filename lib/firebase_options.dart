// Generated from Firebase Console / google-services.json (Android).
// Add an iOS app in Firebase and run `flutterfire configure` to refresh iOS values.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Set false only for local testing without Firebase.
const bool kFirebaseStorageEnabled = true;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Firebase web options not configured.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Firebase not configured for this platform.');
    }
  }

  /// Android package: com.vauto.io (`mobilesdk_app_id` matches the com.vauto.io client in google-services.json).
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAq4ZRfA4hFKqcLthYHpvffntoqg65WBPs',
    appId: '1:382727763332:android:a3002d9d592e3f9d8019d1',
    messagingSenderId: '382727763332',
    projectId: 'volvoegyptapp',
    storageBucket: 'volvoegyptapp.firebasestorage.app',
  );

  /// iOS bundle: com.vauto.io (from GoogleService-Info.plist).
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAjOT0I2TvMJFBkaFqEkhYbrOjjveNOBWw',
    appId: '1:382727763332:ios:559647356342a9b98019d1',
    messagingSenderId: '382727763332',
    projectId: 'volvoegyptapp',
    storageBucket: 'volvoegyptapp.firebasestorage.app',
    iosBundleId: 'com.vauto.io',
    iosClientId:
        '382727763332-5fmmnpf9loohn03f3ivn11ds3si29djp.apps.googleusercontent.com',
  );
}
