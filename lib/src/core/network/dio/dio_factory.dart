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
        connectTimeout: const Duration(seconds: 120),
        receiveTimeout: const Duration(seconds: 120), // Longer for SSE
        sendTimeout: const Duration(seconds: 30),
        headers: const {
          'Accept': 'application/json',
        },
        // Don't set Content-Type globally - let Dio set it per request type
        // (application/json for JSON, multipart/form-data with boundary for FormData)
      ),
    );

    dio.interceptors.addAll([
      _authInterceptor,
      _loggingInterceptor,
    ]);

    return dio;
  }
}

