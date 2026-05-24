import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:volvo/data/datasources/remote/volvo_api_service.dart';
import 'package:volvo/data/services/car_registration_storage_service.dart';
import 'package:volvo/data/utils/constants.dart';

final locator = GetIt.instance;

void configureDependencies() {
  final dio = Dio();
  dio.options.baseUrl = kBaseUrl;
  dio.options.headers['Content-Type'] = 'application/json';
  dio.options.validateStatus = (status) => status != null && status < 500;

  locator.registerSingleton<Dio>(dio);
  locator.registerSingleton<VolvoApiService>(VolvoApiService(dio));
  locator.registerSingleton<CarRegistrationStorageService>(
      CarRegistrationStorageService());
}
