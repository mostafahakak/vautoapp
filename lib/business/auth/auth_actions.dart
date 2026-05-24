import 'package:async_redux/async_redux.dart';
import 'package:dio/dio.dart';
import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/data/datasources/remote/volvo_api_service.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/data/models/auth_models.dart';
import 'package:volvo/data/utils/api_errors.dart';
import 'package:volvo/business/auth/auth_state.dart';
import 'package:volvo/business/loyalty/loyalty_theme_pack.dart';

class SocialSignInResult {
  final bool exists;
  final String email;
  final String firstName;
  final String lastName;

  const SocialSignInResult({
    required this.exists,
    this.email = '',
    this.firstName = '',
    this.lastName = '',
  });
}

class LoginAction extends ReduxAction<AppState> {
  final String mobile;
  final String password;

  LoginAction({required this.mobile, required this.password});

  @override
  Future<AppState?> reduce() async {
    dispatch(SetAuthLoadingAction(true));
    try {
      final api = locator<VolvoApiService>();
      final response = await api.login(mobile: mobile, password: password);

      if (response.statusCode == 200) {
        final raw = response.data;
        if (raw is! Map) {
          dispatch(SetAuthErrorAction('Login failed: invalid response'));
          return null;
        }
        try {
          final loginResponse =
              LoginResponse.fromJson(Map<String, dynamic>.from(raw));
          if (loginResponse.access.isEmpty) {
            dispatch(SetAuthErrorAction('Login failed: missing access token'));
            return null;
          }
          return state.copyWith(
            auth: state.auth.copyWith(
              isLoggedIn: true,
              isGuest: false,
              isLoading: false,
              accessToken: loginResponse.access,
              refreshToken: loginResponse.refresh,
              user: loginResponse.userData,
              error: '',
            ),
          );
        } catch (_) {
          dispatch(SetAuthErrorAction(
              'Login failed: unexpected server data. Use your registered mobile number.'));
          return null;
        }
      } else {
        final error = parseDjangoRestError(response.data, fallback: 'Login failed');
        dispatch(SetAuthErrorAction(error));
        return null;
      }
    } on DioError catch (e) {
      final errorMsg = parseDjangoRestError(e.response?.data, fallback: 'Login failed');
      dispatch(SetAuthErrorAction(errorMsg));
      return null;
    } catch (e) {
      dispatch(SetAuthErrorAction(
          e is TypeError || e is FormatException
              ? 'Login failed. Use your registered mobile number (not email).'
              : 'Login failed'));
      return null;
    }
  }
}

class FirebasePhoneAuthAction extends ReduxAction<AppState> {
  final String mobileE164;
  final String idToken;
  final String firstName;
  final String lastName;
  final String? email;

  FirebasePhoneAuthAction({
    required this.mobileE164,
    required this.idToken,
    this.firstName = '',
    this.lastName = '',
    this.email,
  });

  @override
  Future<AppState?> reduce() async {
    dispatch(SetAuthLoadingAction(true));
    try {
      final api = locator<VolvoApiService>();
      final response = await api.firebaseLogin(
        mobile: mobileE164,
        idToken: idToken,
        firstName: firstName,
        lastName: lastName,
        email: email,
      );

      if (response.statusCode == 200) {
        final raw = response.data;
        if (raw is! Map) {
          dispatch(SetAuthLoadingAction(false));
          dispatch(SetAuthErrorAction('Login failed: invalid response'));
          return null;
        }
        try {
          final loginResponse =
              LoginResponse.fromJson(Map<String, dynamic>.from(raw));
          if (loginResponse.access.isEmpty) {
            dispatch(SetAuthLoadingAction(false));
            dispatch(SetAuthErrorAction('Login failed: missing access token'));
            return null;
          }
          return state.copyWith(
            auth: state.auth.copyWith(
              isLoggedIn: true,
              isGuest: false,
              isLoading: false,
              accessToken: loginResponse.access,
              refreshToken: loginResponse.refresh,
              user: loginResponse.userData,
              error: '',
            ),
          );
        } catch (_) {
          dispatch(SetAuthLoadingAction(false));
          dispatch(SetAuthErrorAction('Login failed: unexpected server data.'));
          return null;
        }
      } else {
        dispatch(SetAuthLoadingAction(false));
        final error =
            parseDjangoRestError(response.data, fallback: 'Verification failed');
        dispatch(SetAuthErrorAction(error));
        return null;
      }
    } on DioError catch (e) {
      dispatch(SetAuthLoadingAction(false));
      final errorMsg = parseDjangoRestError(e.response?.data,
          fallback: 'Verification failed');
      dispatch(SetAuthErrorAction(errorMsg));
      return null;
    } catch (_) {
      dispatch(SetAuthLoadingAction(false));
      dispatch(SetAuthErrorAction('Verification failed'));
      return null;
    }
  }
}

class SocialSignInAction extends ReduxAction<AppState> {
  final String idToken;
  SocialSignInResult? result;

  SocialSignInAction({required this.idToken});

  @override
  Future<AppState?> reduce() async {
    dispatch(SetAuthLoadingAction(true));
    try {
      final api = locator<VolvoApiService>();
      final response = await api.socialAuthCheck(idToken: idToken);

      if (response.statusCode == 200) {
        final raw = response.data;
        if (raw is! Map) {
          dispatch(SetAuthLoadingAction(false));
          dispatch(SetAuthErrorAction('Sign-in failed: invalid response'));
          return null;
        }
        final data = Map<String, dynamic>.from(raw);
        final exists = data['exists'] == true;

        if (exists) {
          final loginResponse = LoginResponse.fromJson(data);
          if (loginResponse.access.isEmpty) {
            dispatch(SetAuthLoadingAction(false));
            dispatch(SetAuthErrorAction('Sign-in failed: missing access token'));
            return null;
          }
          result = const SocialSignInResult(exists: true);
          return state.copyWith(
            auth: state.auth.copyWith(
              isLoggedIn: true,
              isGuest: false,
              isLoading: false,
              accessToken: loginResponse.access,
              refreshToken: loginResponse.refresh,
              user: loginResponse.userData,
              error: '',
            ),
          );
        } else {
          dispatch(SetAuthLoadingAction(false));
          final email = (data['email'] as String?) ?? '';
          final name = (data['name'] as String?) ?? '';
          final parts = name.split(' ');
          result = SocialSignInResult(
            exists: false,
            email: email,
            firstName: parts.isNotEmpty ? parts.first : '',
            lastName: parts.length > 1 ? parts.skip(1).join(' ') : '',
          );
          return null;
        }
      } else {
        dispatch(SetAuthLoadingAction(false));
        final error = parseDjangoRestError(response.data, fallback: 'Sign-in failed');
        dispatch(SetAuthErrorAction(error));
        return null;
      }
    } on DioError catch (e) {
      dispatch(SetAuthLoadingAction(false));
      final errorMsg =
          parseDjangoRestError(e.response?.data, fallback: 'Sign-in failed');
      dispatch(SetAuthErrorAction(errorMsg));
      return null;
    } catch (e) {
      dispatch(SetAuthLoadingAction(false));
      dispatch(SetAuthErrorAction(e.toString()));
      return null;
    }
  }
}

class SignupAction extends ReduxAction<AppState> {
  final String email;
  final String mobile;
  final String password;
  final String password2;
  final String firstName;
  final String lastName;

  SignupAction({
    required this.email,
    required this.mobile,
    required this.password,
    required this.password2,
    required this.firstName,
    required this.lastName,
  });

  @override
  Future<AppState?> reduce() async {
    dispatch(SetAuthLoadingAction(true));
    try {
      final api = locator<VolvoApiService>();
      final response = await api.signup(
        email: email,
        mobile: mobile,
        password: password,
        password2: password2,
        firstName: firstName,
        lastName: lastName,
      );

      dispatch(SetAuthLoadingAction(false));

      if (response.statusCode == 201) {
        return null;
      } else {
        final error = parseDjangoRestError(response.data, fallback: 'Signup failed');
        dispatch(SetAuthErrorAction(error));
        return null;
      }
    } on DioError catch (e) {
      final errorMsg = parseDjangoRestError(e.response?.data, fallback: 'Signup failed');
      dispatch(SetAuthErrorAction(errorMsg));
      return null;
    } catch (_) {
      dispatch(SetAuthErrorAction('Signup failed'));
      return null;
    }
  }
}

class FetchProfileAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.getProfile();
      if (response.statusCode == 200) {
        final map = parseVolvoDataMap(response.data);
        if (map != null) {
          final user = UserData.fromJson(map);
          return state.copyWith(
            auth: state.auth.copyWith(user: user),
          );
        }
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class UpdateProfileAction extends ReduxAction<AppState> {
  final String email;
  final String mobile;
  final String firstName;
  final String lastName;

  UpdateProfileAction({
    required this.email,
    required this.mobile,
    required this.firstName,
    required this.lastName,
  });

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.updateProfile(
        email: email,
        mobile: mobile,
        firstName: firstName,
        lastName: lastName,
      );
      if (response.statusCode == 200) {
        final map = parseVolvoDataMap(response.data);
        if (map != null) {
          final user = UserData.fromJson(map);
          return state.copyWith(
            auth: state.auth.copyWith(user: user),
          );
        }
      } else {
        dispatch(SetAuthErrorAction(
            parseDjangoRestError(response.data, fallback: 'Profile update failed')));
        return null;
      }
    } on DioError catch (e) {
      dispatch(SetAuthErrorAction(
          parseDjangoRestError(e.response?.data, fallback: 'Profile update failed')));
      return null;
    } catch (_) {}
    return null;
  }
}

class ContinueAsGuestAction extends ReduxAction<AppState> {
  @override
  AppState? reduce() {
    return state.copyWith(
      auth: state.auth.copyWith(
        isGuest: true,
        isLoggedIn: false,
        accessToken: '',
        refreshToken: '',
        user: null,
        error: '',
      ),
    );
  }
}

class SetLoyaltyThemePackAction extends ReduxAction<AppState> {
  final LoyaltyThemePack pack;

  SetLoyaltyThemePackAction(this.pack);

  @override
  AppState? reduce() {
    LoyaltyThemeBridge.sync(pack);
    return state.copyWith(
      auth: state.auth.copyWith(loyaltyThemePack: pack),
    );
  }
}

class DeleteAccountAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    dispatch(SetAuthLoadingAction(true));
    try {
      final api = locator<VolvoApiService>();
      final response = await api.deleteAccount();
      dispatch(SetAuthLoadingAction(false));
      if (response.statusCode == 200) {
        final pack = state.auth.loyaltyThemePack;
        LoyaltyThemeBridge.sync(pack);
        return state.copyWith(
          auth: AuthState(loyaltyThemePack: pack),
        );
      }
      final error =
          parseDjangoRestError(response.data, fallback: 'Could not delete account');
      dispatch(SetAuthErrorAction(error));
      return null;
    } on DioError catch (e) {
      dispatch(SetAuthLoadingAction(false));
      final errorMsg =
          parseDjangoRestError(e.response?.data, fallback: 'Could not delete account');
      dispatch(SetAuthErrorAction(errorMsg));
      return null;
    } catch (_) {
      dispatch(SetAuthLoadingAction(false));
      dispatch(SetAuthErrorAction('Could not delete account'));
      return null;
    }
  }
}

class LogoutAction extends ReduxAction<AppState> {
  @override
  AppState? reduce() {
    final pack = state.auth.loyaltyThemePack;
    LoyaltyThemeBridge.sync(pack);
    return state.copyWith(
      auth: AuthState(loyaltyThemePack: pack),
    );
  }
}

class SetAuthLoadingAction extends ReduxAction<AppState> {
  final bool loading;
  SetAuthLoadingAction(this.loading);

  @override
  AppState? reduce() {
    return state.copyWith(
      auth: state.auth.copyWith(isLoading: loading, error: ''),
    );
  }
}

class SetAuthErrorAction extends ReduxAction<AppState> {
  final String error;
  SetAuthErrorAction(this.error);

  @override
  AppState? reduce() {
    return state.copyWith(
      auth: state.auth.copyWith(isLoading: false, error: error),
    );
  }
}
