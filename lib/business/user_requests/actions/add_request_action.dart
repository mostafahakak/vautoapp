import 'dart:async';
import 'dart:io';

import 'package:async_redux/async_redux.dart';
import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/business/base/base_action.dart';
import 'package:volvo/business/user_requests/actions/user_requests_action.dart';
import 'package:volvo/business/user_requests/state.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/domain/data/data_model.dart';
import 'package:volvo/domain/params.dart/send_parent_params.dart';
import 'package:volvo/domain/repositories/user_requests_repository.dart';
import 'package:volvo/domain/resources/data_state.dart';

class SendRequestAction extends PayloadAction<SendParentParams?> {
  final UserRequestsRepository _userRequestsRepo =
      locator<UserRequestsRepository>();
  SendRequestAction({SendParentParams? payload}) : super(payload!);

  @override
  Future<AppState> reduce() async {
    final dataState = await _userRequestsRepo.sendRequest(params: payload!);

    if (dataState is DataSuccess) {
      dispatch(SendRequestSuccessAction(dataState.data!));
    }

    if (dataState is DataFailed) {
      dispatch(SendRequestFailureAction(dataState.errorMessage ?? ''));
      throw UserException(dataState.errorMessage ?? '');
    }

    return state;
  }

  @override
  void before() => dispatch(SendRequestRequestAction());

  @override
  String toString() => '[User Requests] SendRequest: $payload';
}

class SendRequestRequestAction extends UserRequestsAction {
  @override
  UserRequestsState reduceUserRequests() {
    return userRequests.copyWith(
      isLoadingSendRequest: true,
      error: '',
    );
  }

  @override
  String toString() => '[User Requests] SendRequestRequest';
}

class SendRequestSuccessAction extends UserRequestsPayloadAction<Data> {
  SendRequestSuccessAction(super.payload);

  @override
  UserRequestsState reduceUserRequests() {
    return userRequests.copyWith(
      isLoadingSendRequest: false,
      data: payload,
      error: '',
    );
  }

  @override
  String toString() => '[User Requests] SendRequestSuccess';
}

class SendRequestFailureAction extends UserRequestsPayloadAction<String> {
  SendRequestFailureAction(String payload) : super(payload);

  @override
  UserRequestsState reduceUserRequests() {
    return userRequests.copyWith(
      isLoadingSendRequest: false,
      error: payload,
    );
  }

  @override
  String toString() => '[User Requests] SendRequestFailure';
}
