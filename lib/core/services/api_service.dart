import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

/// ============================================================
/// API SERVICE — Centralized HTTP Client
/// All API calls go through here. Base URL comes from AppConfig.
/// ============================================================
class ApiService {
  static final Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };

  // ── TRADITIONAL AUTH ───────────────────────────────────────

  /// POST /api/users/login
  static Future<http.Response> login({
    required String email,
    required String password,
  }) {
    return http.post(
      Uri.parse(AppConfig.loginUrl),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
  }

  /// POST /api/users/register
  static Future<http.Response> register({
    required String name,
    required String email,
    required String password,
  }) {
    return http.post(
      Uri.parse(AppConfig.registerUrl),
      headers: _headers,
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
  }

  /// POST /api/users/address
  static Future<http.Response> saveUserLocation({
    required String userId,
    required double lat,
    required double lng,
    String? text,
  }) {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/users/address'),
      headers: _headers,
      body: jsonEncode({
        'userId': userId,
        'lat': lat,
        'lng': lng,
        if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
      }),
    );
  }

  /// GET /api/users/:userId/address
  static Future<http.Response> getUserLocation({
    required String userId,
  }) {
    return http.get(
      Uri.parse('${AppConfig.baseUrl}/api/users/$userId/address'),
      headers: _headers,
    );
  }

  /// GET /api/users/lookup/by-email?email=...
  static Future<http.Response> getUserByEmail({
    required String email,
  }) {
    final encodedEmail = Uri.encodeQueryComponent(email);
    return http.get(
      Uri.parse('${AppConfig.baseUrl}/api/users/lookup/by-email?email=$encodedEmail'),
      headers: _headers,
    );
  }

  // ── FIREBASE AUTH ──────────────────────────────────────────

  /// POST /api/firebase-auth/register
  /// Register user with Firebase
  static Future<http.Response> firebaseRegister({
    required String name,
    required String email,
    required String password,
  }) {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/firebase-auth/register'),
      headers: _headers,
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
  }

  /// POST /api/firebase-auth/login
  /// Verify Firebase ID token
  static Future<http.Response> firebaseLogin({
    required String idToken,
    required String email,
  }) {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/firebase-auth/login'),
      headers: _headers,
      body: jsonEncode({'idToken': idToken, 'email': email}),
    );
  }

  /// POST /api/firebase-auth/logout
  /// Firebase logout
  static Future<http.Response> firebaseLogout({
    required String firebaseUid,
  }) {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/firebase-auth/logout'),
      headers: _headers,
      body: jsonEncode({'firebaseUid': firebaseUid}),
    );
  }

  /// POST /api/firebase-auth/password-reset
  /// Send password reset email
  static Future<http.Response> firebasePasswordReset({
    required String email,
  }) {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/firebase-auth/password-reset'),
      headers: _headers,
      body: jsonEncode({'email': email}),
    );
  }

  /// POST /api/firebase-auth/refresh-token
  /// Refresh Firebase token
  static Future<http.Response> firebaseRefreshToken({
    required String firebaseUid,
  }) {
    return http.post(
      Uri.parse('${AppConfig.baseUrl}/api/firebase-auth/refresh-token'),
      headers: _headers,
      body: jsonEncode({'firebaseUid': firebaseUid}),
    );
  }
}
