import 'package:async_redux/async_redux.dart' show Store, StoreProvider;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/business/interceptors/auth_interceptor.dart';
import 'package:volvo/business/interceptors/pretty_dio_logger.dart';
import 'package:volvo/data/injector.dart';

class VolvoStoreProvider extends StatelessWidget {
  final Widget child;

  const VolvoStoreProvider(this.child, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dio = locator<Dio>();
    final store = locator<Store<AppState>>();

    dio.interceptors.clear();
    dio.interceptors.add(PrettyDioLogger());
    dio.interceptors.add(AuthInterceptor(store));

    return StoreProvider(store: store, child: child);
  }
}
