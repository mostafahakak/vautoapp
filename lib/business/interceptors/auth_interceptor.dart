import 'package:async_redux/async_redux.dart';
import 'package:dio/dio.dart';
import 'package:volvo/business/auth/auth_actions.dart';
import 'package:volvo/business/base/app_state.dart';

class AuthInterceptor extends Interceptor {
  final Store<AppState> store;

  AuthInterceptor(this.store);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final isLoggedIn = store.state.auth.isLoggedIn;
    final accessToken = store.state.auth.accessToken;

    if (isLoggedIn && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    options.headers['Accept-Language'] =
        store.state.settings.locale.isNotEmpty
            ? store.state.settings.locale
            : 'en';

    super.onRequest(options, handler);
  }

  @override
  Future onError(DioError err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && store.state.auth.isLoggedIn) {
      store.dispatch(LogoutAction());
    }
    super.onError(err, handler);
  }
}
