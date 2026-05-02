# Flutter App - Environment Configuration Guide

## 📋 Overview

This guide helps you configure the ABIDANT Flutter app to work with your backend server.

## 🔧 Environment Setup

### 1. **Local Development Setup**

For local development with the backend running on your machine:

```dart
// lib/core/config/app_config.dart
static const String baseUrl = 'http://localhost:5000';
```

Or for Android emulator:
```dart
static const String baseUrl = 'http://10.0.2.2:5000';
```

### 2. **Production Setup**

For production deployment:

```dart
static const String baseUrl = 'https://abident-backend-1.onrender.com';
```

## 🚀 Building the Flutter App

### Prerequisites
- Flutter SDK installed (3.9.2 or higher)
- Node.js backend running on port 5000
- Firebase configuration (if using authentication)

### Step-by-Step Build Instructions

#### 1. **Install Dependencies**
```bash
cd abident_application
flutter pub get
```

#### 2. **Clean Build** (Recommended)
```bash
flutter clean
flutter pub get
```

#### 3. **Verify Configuration**
```bash
flutter analyze
```

#### 4. **Build for Specific Platform**

**Android:**
```bash
flutter build apk
# or
flutter build app-bundle
```

**iOS:**
```bash
flutter build ios
```

**Web:**
```bash
flutter build web
```

**Windows:**
```bash
flutter build windows
```

#### 5. **Run in Debug Mode**
```bash
flutter run
```

## 🔗 API Endpoints

The app communicates with the backend using these endpoints:

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/users/register` | POST | User registration |
| `/api/users/login` | POST | User login |

### Example API Call
```dart
import 'package:http/http.dart' as http;
import 'package:abident_application/core/config/app_config.dart';

Future<void> login(String email, String password) async {
  final response = await http.post(
    Uri.parse(AppConfig.loginUrl),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'email': email, 'password': password}),
  );
  
  if (response.statusCode == 200) {
    // Login successful
  }
}
```

## 🌐 Network Configuration

### Android Network Configuration

For Android emulator to reach localhost:
- Use `10.0.2.2` instead of `localhost`
- Update `pubspec.yaml` if needed for network permissions

### iOS Network Configuration

For development HTTP connections (not HTTPS):
1. Open `ios/Runner/Info.plist`
2. Add:
```xml
<key>NSLocalNetworkUsageDescription</key>
<string>This app connects to your local development server</string>
<key>NSBonjourServices</key>
<array>
  <string>_http._tcp</string>
</array>
```

### Web Network Configuration

For web, ensure CORS is enabled on your backend (already configured in `app.js`).

## 🐛 Troubleshooting

### Issue: Connection Refused
**Solution:** 
- Ensure backend server is running on port 5000
- Check firewall settings
- Verify correct IP address in `AppConfig.baseUrl`

### Issue: CORS Errors
**Solution:**
- Backend already has CORS enabled
- If still having issues, add to backend:
```javascript
app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  credentials: true
}));
```

### Issue: Certificate Errors (Production)
**Solution:**
- Use HTTPS URLs for production
- Ensure SSL certificates are valid

## 📝 Environment Variables Setup

Create a `.env` file in the project root (for future expansion):

```env
# .env
API_BASE_URL=http://localhost:5000
ENVIRONMENT=development
DEBUG=true
```

To use `.env` files, add flutter_dotenv package:

```bash
flutter pub add flutter_dotenv
```

Then update `main.dart`:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load();
  runApp(const MyApp());
}
```

## ✅ Build Verification Checklist

- [ ] Backend server is running (`node server.js`)
- [ ] API endpoints are accessible
- [ ] `AppConfig.baseUrl` is correct for your environment
- [ ] All dependencies are installed (`flutter pub get`)
- [ ] No analyzer errors (`flutter analyze`)
- [ ] Firebase configuration (if needed)
- [ ] Network permissions configured
- [ ] Environment-specific settings updated

## 📦 Build Output Locations

| Platform | Output Location |
|----------|-----------------|
| Android APK | `build/app/outputs/flutter-apk/app-release.apk` |
| Android AAB | `build/app/outputs/bundle/release/app-release.aab` |
| iOS | `build/ios/iphoneos/Runner.app` |
| Web | `build/web/` |
| Windows | `build/windows/runner/Release/` |
| macOS | `build/macos/Build/Products/Release/` |

## 🔐 Security Notes

- Never commit `.env` files with sensitive data
- Use environment-specific configurations
- Keep API keys in secure storage
- Use HTTPS in production
- Validate all user inputs on both client and server

## 📞 Support

For issues or questions:
- Check backend logs: `tail -f server.log`
- Verify network connectivity: `ping localhost`
- Check Flutter version: `flutter --version`
- Review API responses in network tab

---

**Last Updated:** April 19, 2026
