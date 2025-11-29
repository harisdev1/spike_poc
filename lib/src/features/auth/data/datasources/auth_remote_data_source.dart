import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/api_exceptions.dart';
import '../../../../core/network/endpoints/api_endpoints.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../../domain/entities/login_request.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(LoginRequest request);
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<UserModel> login(LoginRequest request) {
    return ApiErrorHandler.executeGuarded(() async {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return UserModel.fromJson(data);
      }
      throw ParsingException(
        message: 'Unexpected response format during login.',
        requestOptions: response.requestOptions,
      );
    });
  }
}
