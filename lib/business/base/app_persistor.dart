import 'package:async_redux/async_redux.dart';
import 'package:async_redux/local_persist.dart';

import 'app_state.dart';

class AppPersistor extends Persistor<AppState> {
  LocalPersist? _persist;

  AppPersistor();

  LocalPersist? get persist {
    _persist ??= LocalPersist('volvo');

    return _persist;
  }

  @override
  Future<AppState?> readState() async {
    final localState = (await persist?.loadJson());
    if (localState != null) {
      return AppState.fromJson(localState as Map<String, dynamic>);
    }
    return null;
  }

  @override
  Future<void> deleteState() async {
    await persist?.delete();
  }

  @override
  Future<void> persistDifference({
    required AppState? lastPersistedState,
    required AppState newState,
  }) async {
    if (lastPersistedState != newState) {
      await persist?.saveJson(newState.toJson());
    }
  }

  @override
  Future<void> saveInitialState(AppState state) => persistDifference(
        lastPersistedState: null,
        newState: state,
      );

  @override
  Duration get throttle => const Duration(seconds: 2);
}
