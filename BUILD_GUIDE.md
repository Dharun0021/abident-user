# 🚀 ABIDANT Flutter App - Build Guide

## 📋 Prerequisites

Before building the app, ensure you have:

- ✅ Flutter SDK 3.9.2 or higher
- ✅ Dart SDK (included with Flutter)
- ✅ Platform-specific requirements:
  - **Android**: Android SDK, Android Studio
  - **iOS**: Xcode (macOS only)
  - **Web**: Any modern web browser
  - **Windows**: Windows 10+ with Visual Studio or MinGW
  - **macOS**: Xcode Command Line Tools

## ⚙️ Step 1: Verify Environment Setup

### Check Flutter Installation
```bash
flutter --version
dart --version
flutter doctor
```

Expected output should show ✓ for Flutter SDK and Dart SDK.

## ⚙️ Step 2: Configure Backend Server URL

Edit `lib/core/config/app_config.dart` and set the appropriate environment:

### For Local Development
```dart
static final EnvironmentConfig _config = EnvironmentConfig.development();
```

### For Android Emulator
```dart
static final EnvironmentConfig _config = EnvironmentConfig.developmentAndroid();
```

### For Production
```dart
static final EnvironmentConfig _config = EnvironmentConfig.production();
```

## ⚙️ Step 3: Prepare the Project

```bash
# Navigate to project directory
cd abident_application

# Clean previous builds
flutter clean

# Get dependencies
flutter pub get

# (Optional) Analyze code for errors
flutter analyze
```

## 🔨 Step 4: Build for Different Platforms

### Android Build

#### APK (For testing)
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

#### App Bundle (For Play Store)
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`

### iOS Build

```bash
flutter build ios --release
```
Output: `build/ios/iphoneos/Runner.app`

**Note:** Requires a Mac with Xcode installed.

### Web Build

```bash
flutter build web --release
```
Output: `build/web/`

Serve locally:
```bash
cd build/web
python -m http.server 8000
# or
npx http-server
```

### Windows Build

```bash
flutter build windows --release
```
Output: `build/windows/runner/Release/`

### macOS Build

```bash
flutter build macos --release
```
Output: `build/macos/Build/Products/Release/`

## 🧪 Step 5: Test Before Building

### Run in Debug Mode
```bash
flutter run
```

### Run on Specific Device
```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device_id>
```

## 📦 Step 6: Distribute the Build

### Android (Play Store)
1. Build App Bundle: `flutter build appbundle --release`
2. Sign with keystore (if not already signed)
3. Upload to Google Play Console

### iOS (App Store)
1. Build IPA: `flutter build ipa --release`
2. Upload to App Store Connect using Xcode
3. Submit for review

### Web
1. Build Web: `flutter build web --release`
2. Deploy `build/web/` folder to your hosting service
3. Examples: Firebase Hosting, Vercel, Netlify

## 🔐 Android Signing (Important for Release)

### Generate Signing Key
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### Configure Signing
Create or edit `android/key.properties`:
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=../upload-keystore.jks
```

### Build Signed APK
```bash
flutter build apk --release
```

## 🐛 Troubleshooting Common Issues

### Issue: "No connected devices found"
**Solution:**
```bash
flutter devices  # Check available devices
# Enable developer mode on Android device and connect via USB
# Or launch Android emulator: emulator -avd <emulator_name>
```

### Issue: "SDK not found"
**Solution:**
```bash
flutter pub get
flutter pub upgrade
```

### Issue: "GRADLE_HOME or gradle not found"
**Solution:**
```bash
flutter clean
flutter doctor --android-licenses  # Accept Android licenses
flutter pub get
```

### Issue: "Pod install fails" (iOS)
**Solution:**
```bash
cd ios
rm Podfile.lock
pod install --repo-update
cd ..
```

### Issue: "Connection to backend refused"
**Solution:**
- Ensure backend is running: `node server.js`
- Verify correct URL in `app_config.dart`
- Check firewall settings
- For Android emulator, use `10.0.2.2` instead of `localhost`

### Issue: "CORS error"
**Solution:**
- Backend already has CORS enabled in `app.js`
- If issue persists, check network tab in browser DevTools

## ✅ Build Verification Checklist

- [ ] Flutter version is 3.9.2 or higher
- [ ] Backend server is running on port 5000
- [ ] `AppConfig` environment is set correctly
- [ ] `flutter analyze` shows no errors
- [ ] Dependencies installed: `flutter pub get`
- [ ] Firebase configuration (if using auth)
- [ ] Android/iOS/Web platform requirements met
- [ ] Test run successful: `flutter run`

## 📝 Build Configuration Files

### pubspec.yaml
Contains all dependencies and app metadata.

### android/build.gradle
Android-specific build configuration.

### ios/Podfile
iOS dependency management.

### web/index.html
Web app entry point.

### windows/CMakeLists.txt
Windows-specific build configuration.

## 📊 Build Size Optimization

### Remove Unused Dependencies
```bash
flutter pub deps --no-dev
# Review and remove unused packages
flutter pub get
```

### Enable Shrinking (Android)
```bash
flutter build apk --split-per-abi --release
```

### Optimize Web Bundle
```bash
flutter build web --release --dart-define=FLUTTER_WEB_USE_SKIA=false
```

## 🚀 Deployment Checklist

- [ ] Change `AppConfig._config` to production settings
- [ ] Disable debug logging in production
- [ ] Test on actual devices
- [ ] Verify API endpoints are accessible
- [ ] Check Firebase configuration
- [ ] Test all user flows end-to-end
- [ ] Generate signed APK/AAB for Android
- [ ] Sign and notarize for iOS/macOS
- [ ] Test deep linking and notifications
- [ ] Prepare release notes

## 📞 Quick Commands Reference

```bash
# Cleanup
flutter clean

# Get dependencies
flutter pub get

# Analyze code
flutter analyze

# Test
flutter test

# Run
flutter run
flutter run -d <device_id>

# Build
flutter build apk
flutter build appbundle
flutter build ios
flutter build web
flutter build windows
flutter build macos

# Version check
flutter --version
dart --version
flutter doctor
```

## 🔗 Useful Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Build and Release](https://flutter.dev/docs/deployment)
- [Android Play Store Deployment](https://flutter.dev/docs/deployment/android)
- [iOS App Store Deployment](https://flutter.dev/docs/deployment/ios)
- [Web Deployment](https://flutter.dev/docs/deployment/web)

---

**Last Updated:** April 19, 2026

For more help, run: `flutter doctor`
