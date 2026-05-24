import 'package:async_redux/async_redux.dart' show Store;
import 'package:flutter/foundation.dart';
import 'package:is_first_run/is_first_run.dart';
import 'package:volvo/business/base/action_observer.dart';
import 'package:volvo/business/base/app_persistor.dart';
import 'package:volvo/business/base/app_state.dart';

final persistor = AppPersistor();

Future<Store<AppState>> configureStore() async {
  AppState? initialState = await persistor.readState();
  bool isFirstRun = await IsFirstRun.isFirstRun();

  if (initialState == null || isFirstRun) {
    initialState = AppState();
    await persistor.saveInitialState(initialState);
  }

  var store = Store<AppState>(
    initialState: initialState,
    actionObservers: !kReleaseMode ? [VolvoActionObserver()] : null,
    persistor: persistor,
  );

  return store;
}
