import 'dart:convert';
import 'dart:math';

import 'dart:io' show Platform;

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:volvo/firebase_options.dart';

class SocialAuthResult {
  final String idToken;
  final String email;
  final String firstName;
  final String lastName;

  const SocialAuthResult({
    required this.idToken,
    required this.email,
    required this.firstName,
    required this.lastName,
  });
}

String _generateNonce([int length = 32]) {
  const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
  final random = Random.secure();
  return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
}

String _sha256ofString(String input) {
  final bytes = utf8.encode(input);
  final digest = sha256.convert(bytes);
  return digest.toString();
}

Future<SocialAuthResult> signInWithApple() async {
  final rawNonce = _generateNonce();
  final nonce = _sha256ofString(rawNonce);

  final appleCredential = await SignInWithApple.getAppleIDCredential(
    scopes: [
      AppleIDAuthorizationScopes.email,
      AppleIDAuthorizationScopes.fullName,
    ],
    nonce: nonce,
  );

  final oauthCredential = OAuthProvider('apple.com').credential(
    idToken: appleCredential.identityToken,
    rawNonce: rawNonce,
  );

  final userCredential =
      await FirebaseAuth.instance.signInWithCredential(oauthCredential);
  final firebaseUser = userCredential.user!;
  final firebaseIdToken = await firebaseUser.getIdToken();

  final firstName = appleCredential.givenName ?? firebaseUser.displayName?.split(' ').first ?? '';
  final lastName = appleCredential.familyName ??
      (firebaseUser.displayName != null && firebaseUser.displayName!.contains(' ')
          ? firebaseUser.displayName!.split(' ').skip(1).join(' ')
          : '');
  final email = appleCredential.email ?? firebaseUser.email ?? '';

  return SocialAuthResult(
    idToken: firebaseIdToken!,
    email: email,
    firstName: firstName,
    lastName: lastName,
  );
}

Future<SocialAuthResult> signInWithGoogle() async {
  final googleSignIn = GoogleSignIn(
    scopes: ['email'],
    clientId: Platform.isIOS ? DefaultFirebaseOptions.ios.iosClientId : null,
  );
  final googleUser = await googleSignIn.signIn();
  if (googleUser == null) {
    throw Exception('Google Sign-In was cancelled');
  }

  final googleAuth = await googleUser.authentication;
  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth.accessToken,
    idToken: googleAuth.idToken,
  );

  final userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);
  final firebaseUser = userCredential.user!;
  final firebaseIdToken = await firebaseUser.getIdToken();

  final displayName = googleUser.displayName ?? '';
  final parts = displayName.split(' ');
  final firstName = parts.isNotEmpty ? parts.first : '';
  final lastName = parts.length > 1 ? parts.skip(1).join(' ') : '';
  final email = googleUser.email;

  return SocialAuthResult(
    idToken: firebaseIdToken!,
    email: email,
    firstName: firstName,
    lastName: lastName,
  );
}
