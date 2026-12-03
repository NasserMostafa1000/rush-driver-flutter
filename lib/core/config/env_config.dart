import 'api_config.dart';

/// Supported runtime environments.
enum Environment {
  development,
  staging,
  production,
}

/// Centralized environment configuration.
///
/// Switch via `--dart-define=ENV=production` (or staging).
/// Defaults to [Environment.development].
abstract final class EnvConfig {
  static const String _envName = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );

  static Environment get environment {
    return switch (_envName.toLowerCase()) {
      'production' || 'prod' => Environment.production,
      'staging' || 'stage' => Environment.staging,
      _ => Environment.development,
    };
  }

  static bool get isDevelopment => environment == Environment.development;
  static bool get isStaging => environment == Environment.staging;
  static bool get isProduction => environment == Environment.production;

  /// Offline / seed mode. Live API is the default.
  static const bool useMock = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: false,
  );

  /// Rush-Backend `/api/v1` root — see [ApiConfig].
  static String get apiBaseUrl => ApiConfig.resolve(environment);

  static bool get enableLogging => !isProduction;

  static Duration get connectTimeout => const Duration(seconds: 30);
  static Duration get receiveTimeout => const Duration(seconds: 60);
  static Duration get sendTimeout => const Duration(seconds: 60);
}
