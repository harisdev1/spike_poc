import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import '../logger/app_logger.dart';

@lazySingleton
class AppNavigatorObserver extends NavigatorObserver {
  AppNavigatorObserver(this._logger);

  final AppLogger _logger;

  @override
  void didPush(Route route, Route? previousRoute) {
    _logger.i('Navigation push -> ${route.settings.name}');
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    _logger.i('Navigation pop -> ${route.settings.name}');
    super.didPop(route, previousRoute);
  }
}

