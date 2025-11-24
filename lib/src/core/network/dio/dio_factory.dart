import 'package:dio/dio.dart';

import '../../config/app_secrets.dart';
import '../interceptors/auth_interceptor.dart';
import '../interceptors/logging_interceptor.dart';

class DioFactory {
  DioFactory(this._authInterceptor, this._loggingInterceptor);

  final AuthInterceptor _authInterceptor;
  final LoggingInterceptor _loggingInterceptor;

  Dio create(AppSecrets secrets) {
    final dio = Dio(
      BaseOptions(
        baseUrl: secrets.apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      _authInterceptor,
      _loggingInterceptor,
    ]);

    return dio;
  }
}

