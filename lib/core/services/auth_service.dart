import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const String _emailKey = 'user_email';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _loginMethodKey = 'login_method'; // 'email', 'firebase', or 'google'
  static const String _firebaseUidKey = 'firebase_uid';
  static const String _userNameKey = 'user_name';
  static const String _userIdKey = 'user_id';
  static const String _doctorIdKey = 'selected_doctor_id';
  static const String _doctorNameKey = 'selected_doctor_name';
  static const String _doctorSpecializationKey = 'selected_doctor_specialization';
  static const String _tokenKey = 'jwt_token';

  // LOCAL STORAGE METHODS
  static final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // 🔒 Secure Storage Instance
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  // ✅ LOCAL STORAGE METHODS
  static Future<void> saveLoginData({
    required String email,
    String loginMethod = 'email',
    String? firebaseUid,
    String? userName,
    String? userId,
    String? token,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emailKey, email);
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_loginMethodKey, loginMethod);
    
    if (firebaseUid != null) {
      await prefs.setString(_firebaseUidKey, firebaseUid);
    }
    if (userName != null) {
      await prefs.setString(_userNameKey, userName);
    }
    if (userId != null) {
      await prefs.setString(_userIdKey, userId);
    }

    // 🔒 Store JWT token in SECURE storage
    if (token != null) {
      await _secureStorage.write(key: _tokenKey, value: token);
    }
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  static Future<String?> getSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  static Future<String?> getSavedUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  static Future<String?> getLoginMethod() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_loginMethodKey);
  }

  static Future<String?> getFirebaseUid() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_firebaseUidKey);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  // 🔒 Retrieve JWT token from SECURE storage
  static Future<String?> getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_loginMethodKey);
    await prefs.remove(_firebaseUidKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userIdKey);
    
    // 🔒 Remove token from SECURE storage
    await _secureStorage.delete(key: _tokenKey);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _secureStorage.deleteAll();
  }

  // 🔥 FIREBASE AUTH METHODS

  /// Register with Firebase
  static Future<UserCredential?> firebaseRegister({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw Exception('Password is too weak');
      } else if (e.code == 'email-already-in-use') {
        throw Exception('Email already in use');
      } else if (e.code == 'invalid-email') {
        throw Exception('Invalid email format');
      } else {
        throw Exception('Registration failed: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  /// Sign in with Firebase
  static Future<UserCredential?> firebaseLogin({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('User not found');
      } else if (e.code == 'wrong-password') {
        throw Exception('Wrong password');
      } else if (e.code == 'invalid-email') {
        throw Exception('Invalid email format');
      } else if (e.code == 'user-disabled') {
        throw Exception('User account is disabled');
      } else {
        throw Exception('Login failed: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  /// Get Firebase ID Token
  static Future<String?> getFirebaseIdToken() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        final token = await user.getIdToken();
        return token;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get ID token: $e');
    }
  }

  /// Firebase Sign Out
  static Future<void> firebaseSignOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  /// Send Password Reset Email
  static Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('User not found');
      } else {
        throw Exception('Failed to send reset email: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  /// Get Current Firebase User
  static User? getCurrentUser() {
    return _firebaseAuth.currentUser;
  }

  /// Check if Firebase User is Authenticated
  static Future<bool> isFirebaseAuthenticated() async {
    final user = _firebaseAuth.currentUser;
    return user != null;
  }

  /// Update User Profile
  static Future<void> updateUserProfile({
    String? displayName,
    String? photoURL,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        await user.updateProfile(
          displayName: displayName,
          photoURL: photoURL,
        );
      }
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  // 👨‍⚕️ DOCTOR SELECTION METHODS

  /// Save selected doctor information
  static Future<void> saveDoctorSelection({
    required String doctorId,
    required String doctorName,
    required String doctorSpecialization,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_doctorIdKey, doctorId);
    await prefs.setString(_doctorNameKey, doctorName);
    await prefs.setString(_doctorSpecializationKey, doctorSpecialization);
  }

  /// Get selected doctor ID
  static Future<String?> getSelectedDoctorId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_doctorIdKey);
  }

  /// Get selected doctor name
  static Future<String?> getSelectedDoctorName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_doctorNameKey);
  }

  /// Get selected doctor specialization
  static Future<String?> getSelectedDoctorSpecialization() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_doctorSpecializationKey);
  }

  /// Check if a doctor is selected
  static Future<bool> hasDoctorSelected() async {
    final doctorId = await getSelectedDoctorId();
    return doctorId != null && doctorId.isNotEmpty;
  }

  /// Clear doctor selection
  static Future<void> clearDoctorSelection() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_doctorIdKey);
    await prefs.remove(_doctorNameKey);
    await prefs.remove(_doctorSpecializationKey);
  }

  /// Get complete doctor info
  static Future<Map<String, String?>> getDoctorInfo() async {
    return {
      'id': await getSelectedDoctorId(),
      'name': await getSelectedDoctorName(),
      'specialization': await getSelectedDoctorSpecialization(),
    };
  }
}
