import 'package:dio/dio.dart';

import '../../services/session_service.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._sessionService);

  final SessionService _sessionService;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // For login endpoint, don't add auth header
    if (options.path.contains('/auth/login')) {
      // Ensure Content-Type is set for JSON requests
      if (options.data is! FormData && !options.headers.containsKey('Content-Type')) {
        options.headers['Content-Type'] = 'application/json';
      }
      super.onRequest(options, handler);
      return;
    }

    // For nutrition records endpoint (old API), use spike token as Bearer
    if (options.path.contains('/nutrition_records') || 
        options.uri.toString().contains('/nutrition_records')) {
      final user = await _sessionService.getUser();
      if (user != null && user.spikeToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer ${user.spikeToken}';
      }
      // Ensure Content-Type is set for JSON requests
      if (options.data is! FormData && !options.headers.containsKey('Content-Type')) {
        options.headers['Content-Type'] = 'application/json';
      }
      super.onRequest(options, handler);
      return;
    }

    // For nutrition endpoints (upload, stream), use both Bearer token and spikeToken
    if (options.path.contains('/nutrition/')) {
      final user = await _sessionService.getUser();
      if (user != null) {
        if (user.token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer ${user.token}';
        }
        if (user.spikeToken.isNotEmpty) {
          options.headers['x-spike-token'] = user.spikeToken;
        }
      }
      // Don't set Content-Type for FormData - Dio handles it automatically with boundary
      // For other data types, ensure Content-Type is set
      if (options.data is! FormData && !options.headers.containsKey('Content-Type')) {
        options.headers['Content-Type'] = 'application/json';
      }
      super.onRequest(options, handler);
      return;
    }

    // For other endpoints, use JWT token
    final user = await _sessionService.getUser();
    if (user != null && user.token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer ${user.token}';
    }
    
    // Ensure Content-Type is set for JSON requests
    if (options.data is! FormData && !options.headers.containsKey('Content-Type')) {
      options.headers['Content-Type'] = 'application/json';
    }

    super.onRequest(options, handler);
  }
}
