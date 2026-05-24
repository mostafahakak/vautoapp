import 'dart:io';

import 'package:dio/dio.dart';
import 'package:volvo/domain/resources/data_state.dart';
import 'package:retrofit/dio.dart';

Future<DataState<T>> handleApiResponse<T>(
  Future<HttpResponse<T>> callback,
) async {
  try {
    final res = await callback;

    if (res.response.statusCode == HttpStatus.ok) {
      return DataSuccess(res.data);
    }

    return DataFailed(
      DioError(
        error: res.response.statusCode,
        response: res.response,
        requestOptions: res.response.requestOptions,
        type: DioErrorType.response,
      ),
      errorMessage: res.response.statusMessage ?? '',
    );
  } on DioError catch (error) {
    return DataFailed(
      error,
      errorMessage: error.response?.data['message'] ?? '',
    );
  }
}
