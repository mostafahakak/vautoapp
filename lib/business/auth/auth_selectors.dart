import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/data/models/auth_models.dart';

bool useIsLoggedIn() => useSelector<bool>((state) => state.auth.isLoggedIn);

bool useIsGuest() => useSelector<bool>((state) => state.auth.isGuest);

bool useAuthLoading() => useSelector<bool>((state) => state.auth.isLoading);

String useAuthError() => useSelector<String>((state) => state.auth.error);

String useAccessToken() => useSelector<String>((state) => state.auth.accessToken);

UserData? useCurrentUser() => useSelector<UserData?>((state) => state.auth.user);

bool useIsAccountVerified() =>
    useSelector<bool>((state) => state.auth.user?.isVerified ?? false);

/// Same home category grid as guest (dimmed, only Used cars fully open) until the account is admin-approved.
bool useIsHomeGuestMode() => useSelector<bool>((state) {
      if (state.auth.isGuest) return true;
      if (!state.auth.isLoggedIn) return false;
      return state.auth.user?.isVerified != true;
    });
