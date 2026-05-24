import 'package:dio/dio.dart';
import 'package:volvo/domain/data/data_model.dart';
import 'package:retrofit/retrofit.dart';
import 'package:volvo/domain/params.dart/send_parent_params.dart';
part 'user_requests_api_service.g.dart';

@RestApi()
abstract class UserRequestsApiService {
  factory UserRequestsApiService(Dio dio) = _UserRequestsApiService;

  @POST('/mobileapp')
  Future<HttpResponse<Data>> sendRequest(
    @Body() SendParentParams params,
  );
}
