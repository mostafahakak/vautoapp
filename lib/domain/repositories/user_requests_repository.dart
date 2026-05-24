import 'package:volvo/domain/data/data_model.dart';
import 'package:volvo/domain/params.dart/send_parent_params.dart';
import 'package:volvo/domain/resources/data_state.dart';

abstract class UserRequestsRepository {
  Future<DataState<Data>> sendRequest({required SendParentParams params});
}
