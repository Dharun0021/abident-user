/// ============================================================
/// APP CONFIGURATION — Environment Settings
/// ============================================================
/// To switch between environments, change the environment below.
///
/// 🟢 Production  : https://abident-backend-1.onrender.com
/// 🟡 Staging     : https://staging-api.abident.com
/// 🔵 Dev (Web)   : http://localhost:5000
/// 🔵 Dev (Android): http://10.0.2.2:5000
/// ============================================================

import 'environment_config.dart';

class AppConfig {
  // ✏️ Change this to switch environments
  // Development options:
  //   - EnvironmentConfig.development()        (Local/Web/iOS)
  //   - EnvironmentConfig.developmentAndroid() (Android Emulator)
  // Production options:
  //   - EnvironmentConfig.production()
  //   - EnvironmentConfig.staging()
  static final EnvironmentConfig _config = EnvironmentConfig.production();

  static String get baseUrl => _config.baseUrl;
  static bool get enableLogging => _config.enableLogging;
  static int get timeoutSeconds => _config.timeoutSeconds;
  static Environment get environment => _config.environment;

  // ── API Endpoints ──────────────────────────────────────────
  static const String registerEndpoint = '/api/users/register';
  static const String loginEndpoint    = '/api/users/login';

  // ── Full URLs (derived — do NOT edit these) ────────────────
  static String get registerUrl => '$baseUrl$registerEndpoint';
  static String get loginUrl    => '$baseUrl$loginEndpoint';

  // ── Configuration Info ─────────────────────────────────────
  static void printConfig() {
    if (enableLogging) {
      print('═══════════════════════════════════════');
      print('📱 ABIDANT App Configuration');
      print('═══════════════════════════════════════');
      print('🌍 Environment: $environment');
      print('🔗 Base URL: $baseUrl');
      print('⏱️  Timeout: ${timeoutSeconds}s');
      print('📝 Logging: ${enableLogging ? 'Enabled' : 'Disabled'}');
      print('═══════════════════════════════════════');
    }
  }
}
