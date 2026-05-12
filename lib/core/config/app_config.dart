/// ============================================================
/// APP CONFIGURATION — Local Development Mode
/// ============================================================
/// 🔵 Local (Android Emulator) : http://10.0.2.2:5000
/// ============================================================

import 'environment_config.dart';

class AppConfig {
  // ✏️ Application is locked to Production Mode
  static final EnvironmentConfig _config = EnvironmentConfig.production();

  static String get baseUrl => _config.baseUrl;
  static bool get enableLogging => _config.enableLogging;
  static int get timeoutSeconds => _config.timeoutSeconds;
  static Environment get environment => _config.environment;

  // ── API Endpoints ──────────────────────────────────────────
  static const String registerEndpoint    = '/api/users/register';
  static const String loginEndpoint       = '/api/users/login';
  static const String saveAddressEndpoint = '/api/address/save';
  static const String getAddressEndpoint  = '/api/address'; // + /:userId
  static const String createBookingEndpoint = '/api/booking/create';
  static const String getUserBookingsEndpoint = '/api/booking/user';
  static const String updateFcmTokenEndpoint = '/api/users/fcm-token';

  // Doctor availability (public — no auth needed)
  static const String availabilityByDoctorEndpoint = '/api/availability/doctor'; // + /:doctorId
  static const String allDoctorsEndpoint = '/api/doctor/all';

  // ── Full URLs (derived — do NOT edit these) ────────────────
  static String get registerUrl    => '$baseUrl$registerEndpoint';
  static String get loginUrl       => '$baseUrl$loginEndpoint';
  static String get saveAddressUrl => '$baseUrl$saveAddressEndpoint';
  static String get createBookingUrl => '$baseUrl$createBookingEndpoint';
  static String get getUserBookingsUrl => '$baseUrl$getUserBookingsEndpoint';
  static String getAddressUrl(String userId) => '$baseUrl$getAddressEndpoint/$userId';
  static String getDoctorAvailabilityUrl(String doctorId) =>
      '$baseUrl$availabilityByDoctorEndpoint/$doctorId';
  static String get allDoctorsUrl => '$baseUrl$allDoctorsEndpoint';

  // ── Configuration Info ─────────────────────────────────────
  static void printConfig() {
    if (enableLogging) {
      print('═══════════════════════════════════════');
      print('📱 ABIDANT App (LOCAL MODE)');
      print('═══════════════════════════════════════');
      print('🌍 Environment: $environment');
      print('🔗 Base URL: $baseUrl');
      print('⏱️  Timeout: ${timeoutSeconds}s');
      print('📝 Logging: ${enableLogging ? 'Enabled' : 'Disabled'}');
      print('═══════════════════════════════════════');
    }
  }
}
