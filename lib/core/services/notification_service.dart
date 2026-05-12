import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:abident_application/core/theme/app_colors.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final ValueNotifier<List<Map<String, dynamic>>> notificationsNotifier = 
      ValueNotifier<List<Map<String, dynamic>>>([]);

  static Future<void> initialize() async {
    // Load existing notifications
    await _loadNotifications();

    // Request permission for iOS
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Initialize local notifications
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_onMessage);

    // Handle notification tap when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

    // Get FCM token and update backend
    final token = await _firebaseMessaging.getToken();
    if (token != null) {
      await _updateFcmToken(token);
    }

    // Listen for token refresh
    _firebaseMessaging.onTokenRefresh.listen(_updateFcmToken);
  }

  static Future<void> _loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? notificationsJson = prefs.getString('saved_notifications');
      if (notificationsJson != null) {
        final List<dynamic> decoded = jsonDecode(notificationsJson);
        notificationsNotifier.value = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (e) {
      debugPrint('Error loading notifications: $e');
    }
  }

  static Future<void> _saveNotification(RemoteMessage message) async {
    try {
      final notification = {
        'id': message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        'title': message.notification?.title ?? 'Appointment Update',
        'body': message.notification?.body ?? 'You have an appointment update',
        'timestamp': DateTime.now().toIso8601String(),
        'data': message.data,
        'isRead': false,
      };

      final updatedList = [notification, ...notificationsNotifier.value];
      // Keep only last 50 notifications
      if (updatedList.length > 50) {
        updatedList.removeRange(50, updatedList.length);
      }
      
      notificationsNotifier.value = updatedList;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_notifications', jsonEncode(updatedList));
    } catch (e) {
      debugPrint('Error saving notification: $e');
    }
  }

  static Future<void> markAsRead(String id) async {
    final updatedList = notificationsNotifier.value.map((n) {
      if (n['id'] == id) {
        return {...n, 'isRead': true};
      }
      return n;
    }).toList();
    
    notificationsNotifier.value = updatedList;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_notifications', jsonEncode(updatedList));
  }

  static Future<void> clearAll() async {
    notificationsNotifier.value = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('saved_notifications');
  }

  static Future<void> _updateFcmToken(String token) async {
    try {
      final userToken = await AuthService.getToken();
      if (userToken != null) {
        await ApiService.updateFcmToken(token);
      }
    } catch (e) {
      debugPrint('Error updating FCM token: $e');
    }
  }

  @pragma('vm:entry-point')
  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    debugPrint('Background message: ${message.messageId}');
    // Note: Background handlers run in a separate isolate. 
    // We might need to use a different storage mechanism if we want to update the UI list immediately.
    // But for now, we'll just show the local notification.
    await _showLocalNotification(message);
  }

  static Future<void> _onMessage(RemoteMessage message) async {
    debugPrint('Foreground message: ${message.messageId}');
    await _saveNotification(message);
    await _showLocalNotification(message);
    _showNotificationBanner(message);
  }

  static void _showNotificationBanner(RemoteMessage message) {
    final context = navigatorKey.currentState?.context;
    if (context == null) return;

    final title = message.notification?.title ?? 'Appointment Update';
    final body = message.notification?.body ?? 'You have a new update';
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: const Duration(seconds: 4),
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.notifications_active, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 18),
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> _onMessageOpenedApp(RemoteMessage message) async {
    debugPrint('Message opened app: ${message.messageId}');
    _handleNotificationTap(message);
  }

  static void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    if (response.payload != null) {
      try {
        final data = jsonDecode(response.payload!);
        _navigateToBooking(data);
      } catch (e) {
        debugPrint('Error parsing notification payload: $e');
      }
    }
  }

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'appointment_channel',
      'Appointments',
      channelDescription: 'Appointment notifications',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'Appointment Update',
      message.notification?.body ?? 'You have an appointment update',
      details,
      payload: jsonEncode(message.data),
    );
  }

  static void _handleNotificationTap(RemoteMessage message) {
    final data = message.data;
    _navigateToBooking(data);
  }

  static void _navigateToBooking(Map<String, dynamic> data) {
    final bookingId = data['bookingId'];
    final status = data['status'];

    if (bookingId != null) {
      debugPrint('Navigate to booking: $bookingId with status: $status');
    }
  }
}