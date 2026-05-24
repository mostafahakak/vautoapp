import 'package:volvo/data/datasources/remote/user_requests_api_service.dart';
import 'package:volvo/domain/data/data_model.dart';
import 'package:volvo/domain/params.dart/send_parent_params.dart';
import 'package:volvo/domain/repositories/user_requests_repository.dart';
import 'package:volvo/domain/resources/data_state.dart';

import '../utils/helpers.dart';

class UserRequestsRepositoryImpl implements UserRequestsRepository {
  final UserRequestsApiService _userRequestsService;

  const UserRequestsRepositoryImpl(this._userRequestsService);

  @override
  Future<DataState<Data>> sendRequest({required SendParentParams params}) =>
      handleApiResponse<Data>(
        _userRequestsService.sendRequest(params),
      );
}
