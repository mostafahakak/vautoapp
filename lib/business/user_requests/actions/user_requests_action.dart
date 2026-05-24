import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/business/base/base_action.dart';
import 'package:volvo/business/user_requests/state.dart';

abstract class UserRequestsAction extends BaseAction {
  UserRequestsState reduceUserRequests();

  @override
  AppState reduce() {
    UserRequestsState userRequests = reduceUserRequests();
    return state.copyWith(userRequests: userRequests);
  }
}

abstract class UserRequestsPayloadAction<P> extends PayloadAction<P> {
  UserRequestsState reduceUserRequests();

  UserRequestsPayloadAction(P payload) : super(payload);

  @override
  AppState reduce() {
    UserRequestsState userRequests = reduceUserRequests();
    return state.copyWith(userRequests: userRequests);
  }
}
