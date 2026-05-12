import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import 'package:abident_application/core/services/auth_service.dart';

/// ============================================================
/// API SERVICE — Centralized HTTP Client
/// All API calls go through here. Base URL comes from AppConfig.
/// ============================================================
class ApiService {
  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── TRADITIONAL AUTH ───────────────────────────────────────

  /// POST /api/users/login
  static Future<http.Response> login({
    required String email,
    required String password,
  }) async {
    return http.post(
      Uri.parse(AppConfig.loginUrl),
      headers: await _getHeaders(),
      body: jsonEncode({'email': email, 'password': password}),
    );
  }

  /// POST /api/users/register
  static Future<http.Response> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return http.post(
      Uri.parse(AppConfig.registerUrl),
      headers: await _getHeaders(),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
  }

  /// POST /api/address/save
  static Future<http.Response> saveUserLocation({
    required String userId,
    required double latitude,
    required double longitude,
    required String addressText,
  }) async {
    return http.post(
      Uri.parse(AppConfig.saveAddressUrl),
      headers: await _getHeaders(),
      body: jsonEncode({
        'userId': userId,
        'latitude': latitude,
        'longitude': longitude,
        'addressText': addressText,
      }),
    );
  }

  /// POST /api/booking/create
  static Future<http.Response> createBooking({
    required String doctorId,
    required String visitType,
    required Map<String, dynamic> treatment,
    required Map<String, dynamic> location,
  }) async {
    return http.post(
      Uri.parse(AppConfig.createBookingUrl),
      headers: await _getHeaders(),
      body: jsonEncode({
        'doctorId': doctorId,
        'visitType': visitType,
        'treatment': treatment,
        'location': location,
      }),
    );
  }

  /// GET /api/booking/user
  static Future<http.Response> getUserBookings() async {
    return http.get(
      Uri.parse(AppConfig.getUserBookingsUrl),
      headers: await _getHeaders(),
    );
  }

  /// GET /api/address/:userId
  static Future<http.Response> getUserLocation({
    required String userId,
  }) async {
    return http.get(
      Uri.parse(AppConfig.getAddressUrl(userId)),
      headers: await _getHeaders(),
    );
  }

  /// GET /api/availability/doctor/:doctorId — public (no auth needed)
  /// Returns one document per date with { slots: { slot1, slot2, ... } }
  static Future<http.Response> getDoctorAvailability({
    required String doctorId,
  }) async {
    return http.get(
      Uri.parse(AppConfig.getDoctorAvailabilityUrl(doctorId)),
      headers: {'Content-Type': 'application/json'},
    );
  }

  /// GET /api/doctor/all — public (no auth needed)
  static Future<http.Response> getAllDoctors() async {
    return http.get(
      Uri.parse(AppConfig.allDoctorsUrl),
      headers: {'Content-Type': 'application/json'},
    );
  }

  /// GET /api/users/lookup/by-email?email=...
  static Future<http.Response> getUserByEmail({
    required String email,
  }) async {
    final encodedEmail = Uri.encodeQueryComponent(email);
    return http.get(
      Uri.parse('${AppConfig.baseUrl}/api/users/lookup/by-email?email=$encodedEmail'),
      headers: await _getHeaders(),
    );
  }

  // ── FIREBASE AUTH ──────────────────────────────────────────

  /// POST /api/firebase-auth/register
  /// Register user with Firebase
  static Future<http.Response> firebaseRegister({
    required String name,
    required String email,
    required String password,
  }) async {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/firebase-auth/register'),
      headers: await _getHeaders(),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
  }

  /// POST /api/firebase-auth/login
  /// Verify Firebase ID token
  static Future<http.Response> firebaseLogin({
    required String idToken,
    required String email,
  }) async {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/firebase-auth/login'),
      headers: await _getHeaders(),
      body: jsonEncode({'idToken': idToken, 'email': email}),
    );
  }

  /// POST /api/firebase-auth/logout
  /// Firebase logout
  static Future<http.Response> firebaseLogout({
    required String firebaseUid,
  }) async {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/firebase-auth/logout'),
      headers: await _getHeaders(),
      body: jsonEncode({'firebaseUid': firebaseUid}),
    );
  }

  /// POST /api/firebase-auth/password-reset
  /// Send password reset email
  static Future<http.Response> firebasePasswordReset({
    required String email,
  }) async {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/firebase-auth/password-reset'),
      headers: await _getHeaders(),
      body: jsonEncode({'email': email}),
    );
  }

  /// POST /api/firebase-auth/refresh-token
  /// Refresh Firebase token
  static Future<http.Response> firebaseRefreshToken({
    required String firebaseUid,
  }) async {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/firebase-auth/refresh-token'),
      headers: await _getHeaders(),
      body: jsonEncode({'firebaseUid': firebaseUid}),
    );
  }

  // ── USER MANAGEMENT ────────────────────────────────────────

  /// PUT /api/users/:id
  static Future<http.Response> updateUser({
    required String id,
    required String name,
    required String email,
  }) async {
    return http.put(
      Uri.parse('${AppConfig.baseUrl}/api/users/$id'),
      headers: await _getHeaders(),
      body: jsonEncode({'name': name, 'email': email}),
    );
  }

  /// DELETE /api/users/:id
  static Future<http.Response> deleteUser({
    required String id,
  }) async {
    return http.delete(
      Uri.parse('${AppConfig.baseUrl}/api/users/$id'),
      headers: await _getHeaders(),
    );
  }

  // ── ADDRESS MANAGEMENT ─────────────────────────────────────

  /// PUT /api/address/:id
  static Future<http.Response> updateAddress({
    required String id,
    required double latitude,
    required double longitude,
    required String addressText,
  }) async {
    return http.put(
      Uri.parse('${AppConfig.baseUrl}/api/address/$id'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'latitude': latitude,
        'longitude': longitude,
        'addressText': addressText,
      }),
    );
  }

  /// DELETE /api/address/:id
  static Future<http.Response> deleteAddress({
    required String id,
  }) async {
    return http.delete(
      Uri.parse('${AppConfig.baseUrl}/api/address/$id'),
      headers: await _getHeaders(),
    );
  }

  // ── DOCTOR SELECTION ───────────────────────────────────────

  /// POST /api/users/select-doctor
  /// Allow user to select a doctor
  static Future<http.Response> selectDoctor({
    required String userId,
    required String doctorId,
    String? token,
  }) async {
    final headers = await _getHeaders();
    // Override token if provided
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/users/select-doctor'),
      headers: headers,
      body: jsonEncode({
        'userId': userId,
        'doctorId': doctorId,
      }),
    );
  }

  /// POST /api/user/fcm-token
  /// Update user FCM token for push notifications
  static Future<http.Response> updateFcmToken(String fcmToken) async {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}${AppConfig.updateFcmTokenEndpoint}'),
      headers: await _getHeaders(),
      body: jsonEncode({'fcmToken': fcmToken}),
    );
  }
}
