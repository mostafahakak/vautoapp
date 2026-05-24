import 'package:volvo/business/loyalty/loyalty_theme_pack.dart';
import 'package:volvo/data/models/auth_models.dart';

class AuthState {
  final bool isLoggedIn;
  /// Browse without an account (public catalog only; no JWT).
  final bool isGuest;
  final bool isLoading;
  final String accessToken;
  final String refreshToken;
  final UserData? user;
  final String error;
  /// Testing: accent theme from Loyalty screen (Apply). Persisted with auth.
  final LoyaltyThemePack loyaltyThemePack;

  const AuthState({
    this.isLoggedIn = false,
    this.isGuest = false,
    this.isLoading = false,
    this.accessToken = '',
    this.refreshToken = '',
    this.user,
    this.error = '',
    this.loyaltyThemePack = LoyaltyThemePack.volvoDefault,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    bool? isGuest,
    bool? isLoading,
    String? accessToken,
    String? refreshToken,
    UserData? user,
    String? error,
    LoyaltyThemePack? loyaltyThemePack,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isGuest: isGuest ?? this.isGuest,
      isLoading: isLoading ?? this.isLoading,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      user: user ?? this.user,
      error: error ?? this.error,
      loyaltyThemePack: loyaltyThemePack ?? this.loyaltyThemePack,
    );
  }

  Map<String, dynamic> toJson() => {
        'isLoggedIn': isLoggedIn,
        // Do not persist guest — avoids stale guest after kill/relaunch.
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'user': user?.toJson(),
        'loyaltyThemePack': loyaltyThemePack.storageName,
      };

  factory AuthState.fromJson(Map<String, dynamic> json) {
    final pack = LoyaltyThemePack.fromStorage(
      json['loyaltyThemePack'] as String?,
    );
    return AuthState(
      isLoggedIn: json['isLoggedIn'] ?? false,
      // Guest is never restored from disk — each cold start starts logged-out (not guest).
      isGuest: false,
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      user:
          json['user'] != null ? UserData.fromJson(json['user']) : null,
      loyaltyThemePack: pack,
    );
  }
}
