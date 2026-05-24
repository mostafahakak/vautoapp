import 'package:async_redux/async_redux.dart';
import 'package:flutter_hooks/flutter_hooks.dart' show useStream;
import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/data/injector.dart';

final store = locator<Store<AppState>>();

Dispatch<AppState> useDispatch() => store.dispatch;

typedef Selector<State, Output> = Output Function(State state);
typedef EqualityFn<T> = bool Function(T a, T b);

Output useSelector<Output>(
  Selector<AppState, Output> selector, [
  EqualityFn? equalityFn,
]) {
  final initial = selector(store.state);
  final snap = useStream<Output>(
    store.onChange.map(selector).distinct(equalityFn),
    initialData: initial,
  );

  // useStream can briefly yield waiting with null data; never force-unwrap.
  return snap.data ?? initial;
}
