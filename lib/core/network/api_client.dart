import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../config/app_config.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient.internal();
  ApiClient.internal();
  factory ApiClient() => _instance;
  late Dio dio;
  int retry = 0;

  Future<Dio> getApiClient() async {
    dio = Dio(_getBaseOptions());
    dio.interceptors.clear();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          return handler.next(options);
        },
        onResponse:
            (Response response, ResponseInterceptorHandler handler) async {
          debugPrint('apiresponse');
          debugPrint(response.data.toString());
          return handler.next(response);
        },
        onError: (DioException error, ErrorInterceptorHandler handler) async {
          debugPrint("ERROR MESSAGE:${error.message}");
          return handler.next(error);
        },
      ),
    );
    dio.interceptors.add(LogInterceptor(responseBody: true, requestBody: true));
    return dio;
  }

  BaseOptions _getBaseOptions() {
    return BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
      sendTimeout: const Duration(seconds: 12),
      validateStatus: (status) => true, // Accept all status codes
    );
  }
}