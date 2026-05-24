import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_messaging/firebase_messaging.dart'
    show AuthorizationStatus, FirebaseMessaging;
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:permission_handler/permission_handler.dart';
import 'package:volvo/data/datasources/remote/volvo_api_service.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/firebase_options.dart';

/// Registers FCM with the backend [User.notification_token] on login and app resume.
class FcmService {
  FcmService._();

  static bool _messagingHooked = false;
  static StreamSubscription<String>? _tokenRefreshSub;

  static Future<void> init() async {
    if (!kFirebaseStorageEnabled || kIsWeb) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;
    if (_messagingHooked) return;
    _messagingHooked = true;

    final messaging = FirebaseMessaging.instance;
    if (Platform.isIOS) {
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
    // System notification permission is requested on the home screen (logged-in users).

    _tokenRefreshSub = messaging.onTokenRefresh.listen(
      (t) => _postTokenToBackend(t),
      onError: (Object e) => debugPrint('FCM onTokenRefresh error: $e'),
    );
  }

  /// Current push permission (FCM / system).
  static Future<AuthorizationStatus> getAuthorizationStatus() async {
    if (!kFirebaseStorageEnabled || kIsWeb) {
      return AuthorizationStatus.authorized;
    }
    if (!Platform.isAndroid && !Platform.isIOS) {
      return AuthorizationStatus.authorized;
    }
    final s = await FirebaseMessaging.instance.getNotificationSettings();
    return s.authorizationStatus;
  }

  /// Show the system notification dialog (iOS) or Android 13+ permission prompt.
  static Future<AuthorizationStatus> requestNotificationPermission() async {
    if (!kFirebaseStorageEnabled || kIsWeb) {
      return AuthorizationStatus.authorized;
    }
    if (!Platform.isAndroid && !Platform.isIOS) {
      return AuthorizationStatus.authorized;
    }
    if (Platform.isIOS) {
      final s = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      return s.authorizationStatus;
    }
    // Android: POST_NOTIFICATIONS (13+) and older channels via permission_handler
    final n = await Permission.notification.request();
    if (n.isGranted) {
      // Align with FCM's view of the system after user grants
      final fcm = await FirebaseMessaging.instance.getNotificationSettings();
      return fcm.authorizationStatus;
    }
    return AuthorizationStatus.denied;
  }

  static Future<void> openSystemNotificationSettings() async {
    await openAppSettings();
  }

  static Future<void> syncTokenToBackend() async {
    if (!kFirebaseStorageEnabled || kIsWeb) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;
    try {
      await init();
      final t = await FirebaseMessaging.instance.getToken();
      await _postTokenToBackend(t);
    } catch (e, st) {
      debugPrint('FCM syncTokenToBackend: $e\n$st');
    }
  }

  static Future<void> _postTokenToBackend(String? token) async {
    if (token == null || token.isEmpty) return;
    try {
      final api = locator<VolvoApiService>();
      final r = await api.updateFcmToken(fcmToken: token);
      if (r.statusCode != null && r.statusCode! >= 200 && r.statusCode! < 300) {
        return;
      }
    } catch (e) {
      debugPrint('FCM post token: $e');
    }
  }

  static Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
  }
}
