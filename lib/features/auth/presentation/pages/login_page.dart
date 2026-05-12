import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:abident_application/core/services/auth_service.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../widgets/social_button.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _hidePassword = true;
  bool _isLoading = false;
  String? _errorMessage;
  String? _errorType; // 'register', 'password', or 'other'

  Future<void> _login() async {
    // Validation: Check if fields are empty
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _errorType = null;
    });

    try {
      final response = await ApiService.login(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final user = responseData['user'] as Map<String, dynamic>?;
        final userId = user?['id']?.toString();
        final userName = user?['name']?.toString();
        final userEmail = user?['email']?.toString() ?? _emailController.text;
        final token = responseData['token']?.toString();

        // ✅ Login successful - save and navigate
        await AuthService.saveLoginData(
          email: userEmail,
          loginMethod: 'email',
          userId: userId,
          userName: userName,
          token: token,
        );

        // 📝 LOG USER DETAILS
        print('\n═════════════════════════════════════════');
        print('✅ LOGIN SUCCESSFUL');
        print('═════════════════════════════════════════');
        print('👤 User Email: $userEmail');
        print('🆔 User ID: $userId');
        print('📝 User Name: $userName');
        print('🔐 JWT Token: $token');
        print('📱 Login Method: email');
        print('⏰ Timestamp: ${DateTime.now()}');
        print('═════════════════════════════════════════\n');

        if (mounted) {
          // 🌍 Check if user already has a location stored
          final locationResponse = await ApiService.getUserLocation(userId: userId!);
          bool hasLocation = false;
          
          if (locationResponse.statusCode == 200) {
            final locationData = jsonDecode(locationResponse.body);
            final addresses = locationData['addresses'] as List?;
            hasLocation = addresses != null && addresses.isNotEmpty;
          }

          if (mounted) {
            if (!hasLocation) {
              // Show professional prompt ONLY if address is empty
              await _showProfessionalLocationPrompt(userId: userId);
            }

            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomePage()),
              );
            }
          }
        }
      } else if (response.statusCode == 400) {
        // ❌ Bad request (user not found, validation error)
        final errorResponse = jsonDecode(response.body);
        final message = errorResponse['message'] ?? 'Invalid email or password';
        
        // Check if it's a "user not found" error
        if (message.toLowerCase().contains('not found') || 
            message.toLowerCase().contains('user') ||
            message.toLowerCase().contains('invalid')) {
          setState(() {
            _errorMessage = 'Register first';
            _errorType = 'register';
          });
        } else {
          setState(() {
            _errorMessage = message;
            _errorType = 'other';
          });
        }
      } else if (response.statusCode == 401) {
        // ❌ Unauthorized (wrong password)
        setState(() {
          _errorMessage = 'Please check the password';
          _errorType = 'password';
        });
      } else {
        // ❌ Other server errors
        setState(() {
          _errorMessage = 'Login failed: ${response.statusCode}';
          _errorType = 'other';
        });
      }
    } catch (e) {
      // ❌ Network error - DO NOT LOGIN
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connection error: $e\nServer: ${AppConfig.baseUrl}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Shows a Google-style professional location bottom sheet
  Future<void> _showProfessionalLocationPrompt({required String userId}) async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Allow Location Access',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1C1E),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'To provide you with the best service and find the nearest clinic, we need to know your service location.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF42474E),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(context);
                  await _fetchAndSaveLocation(userId: userId);
                },
                icon: const Icon(Icons.my_location, size: 20),
                label: const Text(
                  'Use Current Location',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Maybe Later',
                style: TextStyle(
                  color: Color(0xFF42474E),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Silently request location permission and save to backend.
  Future<void> _fetchAndSaveLocation({required String? userId}) async {
    if (userId == null || userId.isEmpty) return;
    try {
      final position = await LocationService.getCurrentPosition();
      final addressText = await LocationService.getAddressFromLatLng(
        position.latitude,
        position.longitude,
      );
      await ApiService.saveUserLocation(
        userId: userId,
        latitude: position.latitude,
        longitude: position.longitude,
        addressText: addressText,
      );
    } catch (e) {
      debugPrint('🌍 Location Error: $e');
      if (!mounted) return;

      if (e == 'PERMISSION_PERMANENTLY_DENIED') {
        _showLocationDialog(
          title: 'Permission Required',
          content: 'Location permission is permanently denied. Please enable it in settings to continue.',
          buttonLabel: 'Settings',
          onPressed: () => Geolocator.openAppSettings(),
        );
      } else if (e == 'GPS_DISABLED') {
        _showLocationDialog(
          title: 'GPS is Off',
          content: 'Please turn on your location/GPS services to help us find your address.',
          buttonLabel: 'Turn on GPS',
          onPressed: () => Geolocator.openLocationSettings(),
        );
      }
    }
  }

  /// Helper to show location-related dialogs
  void _showLocationDialog({
    required String title,
    required String content,
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              onPressed();
              Navigator.pop(context);
            },
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      body: SizedBox.expand(
        child: Stack(
          children: [
          SizedBox(
            height: 500,
            width: double.infinity,
            child: Image.asset(
              'assets/images/doctor.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, Color(0xFF0B2D2F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            left: 16,
            right: 16,
            top: isKeyboardOpen ? 80 : 370,
            bottom: isKeyboardOpen ? 12 : 30,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 25,
                    spreadRadius: 5,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    spreadRadius: 2,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 30),
              child: SingleChildScrollView(
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Login to continue to your account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: const Icon(Icons.mail_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordController,
                    obscureText: _hidePassword,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() => _hidePassword = !_hidePassword);
                        },
                        icon: Icon(
                          _hidePassword ? Icons.visibility_off : Icons.visibility,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('Forgot Password?'),
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 8),
                    _buildErrorNotification(),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Login'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Divider(color: Colors.grey.shade200),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'or continue with',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ),
                      Expanded(
                        child: Divider(color: Colors.grey.shade200),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SocialButton(
                    text: 'Continue with Google',
                    onPressed: () {},
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterPage(),
                            ),
                          );
                        },
                        child: const Text('Sign Up'),
                      ),
                    ],
                  ),
                ],
              ),
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorNotification() {
    final isPasswordError = _errorType == 'password';
    final isRegisterError = _errorType == 'register';
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isPasswordError
            ? AppColors.primary
            : isRegisterError
                ? AppColors.primary
                : AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isPasswordError
              ? Icons.lock_outlined
              : isRegisterError
                ? Icons.app_registration_outlined
                : Icons.error_outline,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage ?? 'Unknown error',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _errorMessage = null;
                _errorType = null;
              });
            },
            child: const Icon(
              Icons.close,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
