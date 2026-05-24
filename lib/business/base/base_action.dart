import 'package:async_redux/async_redux.dart';
import 'package:volvo/business/auth/auth_state.dart';
import 'package:volvo/business/settings/state.dart';
import 'package:volvo/business/user_requests/state.dart';
import 'package:volvo/business/volvo_data/volvo_data_state.dart';

import 'app_state.dart';

abstract class BaseAction extends ReduxAction<AppState> {
  UserRequestsState get userRequests => state.userRequests;
  SettingsState get settings => state.settings;
  AuthState get auth => state.auth;
  VolvoDataState get volvoData => state.volvoData;
}

abstract class PayloadAction<P> extends BaseAction {
  final P payload;
  PayloadAction(this.payload);
}
