import 'package:flutter/foundation.dart';

enum AppEnv { dev, prod }

abstract final class AppConfig {
  static const env = String.fromEnvironment('APP_ENV') == 'prod' ? AppEnv.prod : AppEnv.dev;

  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get isDev => env == AppEnv.dev;

  static bool get isProd => env == AppEnv.prod;

  static String get appTitle => isDev ? 'Khmer Culture Dev' : 'Khmer Culture';

  static String? get apiBaseUrl {
    if (_apiBaseUrl.isNotEmpty) return _apiBaseUrl;
    if (isProd) return null;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:8080';
    return 'http://localhost:8080';
  }
}
