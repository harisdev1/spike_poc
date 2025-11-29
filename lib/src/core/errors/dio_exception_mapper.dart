import 'package:dio/dio.dart';

import 'api_exceptions.dart';

class DioExceptionMapper {
  static Failure mapDioExceptionToFailure(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.connectionError:
        return NetworkException(requestOptions: error.requestOptions);

      case DioExceptionType.cancel:
        return CancellationException(
          requestOptions: error.requestOptions,
          message: "",
        );

      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return RequestTimeOutException(
          error.response?.statusCode,
          _extractErrorMessage(error),
          error.requestOptions,
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = _extractErrorMessage(error);

        if (statusCode == null) {
          return ServerException(
            message: message,
            requestOptions: error.requestOptions,
            response: error.response,
          );
        }

        switch (statusCode) {
          case 400:
            return BadRequestException(
              statusCode,
              message,
              error.requestOptions,
            );
          case 401:
            return UnauthorisedException(
              statusCode,
              message,
              error.requestOptions,
            );
          case 403:
            return ForbiddenException(
              statusCode,
              message,
              error.requestOptions,
            );
          case 404:
            return NotFoundRequestException(
              statusCode,
              message,
              error.requestOptions,
            );
          case 422:
            return UnprocessableContent(
              statusCode,
              message,
              error.requestOptions,
            );
          default:
            if (statusCode >= 500) {
              return ServerException(
                statusCode: statusCode,
                message: message,
                requestOptions: error.requestOptions,
                response: error.response,
              );
            }
            return ServerException(
              message: message,
              requestOptions: error.requestOptions,
              response: error.response,
            );
        }

      default:
        return UnknownException(
          requestOptions: error.requestOptions,
          message: _extractErrorMessage(error),
        );
    }
  }

  static String _extractErrorMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic> && data.containsKey("message")) {
      return "${data["message"]}";
    }
    return "${error.response?.statusMessage ?? error.message ?? error.error ?? "Unknown error"}";
  }
}

