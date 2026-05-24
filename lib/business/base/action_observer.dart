import 'package:async_redux/async_redux.dart';
import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/business/base/logger.dart';

class VolvoActionObserver extends ActionObserver<AppState> {
  @override
  void observe(
    ReduxAction<AppState> action,
    int dispatchCount, {
    required bool ini,
  }) {
    if (ini) logger.i(action);
  }
}
