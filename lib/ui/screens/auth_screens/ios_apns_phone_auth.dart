import 'dart:io' show Platform;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:volvo/data/utils/apns_token_wait.dart';

/// Wait until iOS has an APNs device token before starting phone auth.
///
/// Auth rejects the SMS session with `invalid-app-credential` ("Invalid token.")
/// when this token is still missing. Android and web return immediately.
/// A timeout still continues so the reCAPTCHA fallback can run.
Future<void> ensureApnsTokenForPhoneAuth() async {
  if (kIsWeb || !Platform.isIOS) return;
  try {
    await waitForNonEmptyToken(
      readToken: () => FirebaseMessaging.instance.getAPNSToken(),
    );
  } catch (_) {
    // Simulator and some devices never get an APNs token. Continue so
    // Firebase can fall back to reCAPTCHA.
  }
}
