import 'package:dio/dio.dart';

import '../../config/app_secrets.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._secrets);

  final AppSecrets _secrets;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Authorization'] = 'Bearer ${_secrets.apiToken}';
    super.onRequest(options, handler);
  }
}

