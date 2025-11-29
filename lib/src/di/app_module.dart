import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:spike_poc/src/core/services/session_service.dart';

import '../core/config/app_secrets.dart';
import '../core/logger/app_logger.dart';
import '../core/network/dio/dio_factory.dart';
import '../core/network/interceptors/auth_interceptor.dart';
import '../core/network/interceptors/logging_interceptor.dart';

@module
abstract class AppModule {
  @lazySingleton
  AppLogger get logger => AppLogger();

  @lazySingleton
  ImagePicker get imagePicker => ImagePicker();

  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  @lazySingleton
  DioFactory dioFactory(
    AuthInterceptor authInterceptor,
    LoggingInterceptor loggingInterceptor,
  ) => DioFactory(authInterceptor, loggingInterceptor);

  @lazySingleton
  AuthInterceptor authInterceptor(SessionService sessionService) =>
      AuthInterceptor(sessionService);

  @lazySingleton
  LoggingInterceptor loggingInterceptor(AppLogger logger) =>
      LoggingInterceptor(logger);

  @preResolve
  Future<AppSecrets> appSecrets(AppSecretsLoader loader) => loader.load();

  @lazySingleton
  Dio dio(DioFactory factory, AppSecrets secrets) => factory.create(secrets);
}
