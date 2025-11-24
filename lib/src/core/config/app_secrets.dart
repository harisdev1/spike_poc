import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart' show FlutterError;

import 'package:injectable/injectable.dart';

/// Holds the secrets required to talk to the Spike Nutrition API.
class AppSecrets {
  const AppSecrets({required this.apiBaseUrl, required this.apiToken});

  final String apiBaseUrl;
  final String apiToken;
}

/// Loads [AppSecrets] from the bundled JSON file.
@lazySingleton
class AppSecretsLoader {
  static const _assetPath = 'assets/app_secrets.json';
  AppSecrets? _cached;

  Future<AppSecrets> load() async {
    if (_cached != null) {
      return _cached!;
    }

    try {
      final raw = await rootBundle.loadString(_assetPath);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;

      final secrets = AppSecrets(
        apiBaseUrl: decoded['apiBaseUrl'] as String,
        apiToken: decoded['apiToken'] as String,
      );

      if (secrets.apiToken.isEmpty ||
          secrets.apiToken == 'REPLACE_WITH_REAL_TOKEN') {
        throw StateError(
          'Please update assets/app_secrets.json with a valid API token.',
        );
      }

      _cached = secrets;
      return secrets;
    } on FlutterError catch (err) {
      throw StateError(
        'Missing $_assetPath asset: ${err.message}. '
        'Did you forget to add it to pubspec.yaml?',
      );
    } on FormatException catch (err) {
      throw StateError('Failed to parse $_assetPath: ${err.message}');
    }
  }
}
