import 'package:logger/logger.dart';

class AppLogger {
  AppLogger()
      : _logger = Logger(
          printer: PrettyPrinter(
            methodCount: 0,
            colors: false,
          ),
        );

  final Logger _logger;

  void d(String message) => _logger.d(message);

  void i(String message) => _logger.i(message);

  void w(String message) => _logger.w(message);

  void e(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}

