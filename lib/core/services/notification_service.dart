import 'dart:async';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/constants.dart';
import 'firebase_service.dart';

/// Service for handling push notifications
class NotificationService {
  final FirebaseService _firebaseService;
  final Logger _logger = Logger();
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Callback for notification tap
  Function(String chatId, String? messageId)? onNotificationTap;

  NotificationService({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService();

  /// Initialize notification service
  Future<void> initialize({
    Function(String chatId, String? messageId)? onNotificationTap,
  }) async {
    this.onNotificationTap = onNotificationTap;

    // Request permission
    await _requestPermission();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Configure FCM
    await _configureFCM();

    _logger.i('Notification Service initialized');
  }

  /// Request notification permissions
  Future<void> _requestPermission() async {
    final settings = await _firebaseService.messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    _logger.i('Notification permission: ${settings.authorizationStatus}');
  }

  /// Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    // Create notification channel for Android
    const androidChannel = AndroidNotificationChannel(
      'chat_messages',
      'Chat Messages',
      description: 'Notifications for new chat messages',
      importance: Importance.high,
      enableVibration: true,
      enableLights: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  /// Configure Firebase Cloud Messaging
  Future<void> _configureFCM() async {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background/terminated messages when app is opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Get initial message (app opened from terminated state)
    final initialMessage = await _firebaseService.messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage);
    }

    // Subscribe to topics
    await _firebaseService.messaging.subscribeToTopic('all_users');
  }

  /// Handle foreground messages
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    _logger.i('Foreground message received: ${message.messageId}');

    final data = message.data;
    final chatId = data['chatId'] as String?;
    final messageId = data['messageId'] as String?;

    if (chatId != null) {
      await _showLocalNotification(
        id: message.hashCode,
        title: message.notification?.title ?? 'New Message',
        body: message.notification?.body ?? '',
        payload: jsonEncode({'chatId': chatId, 'messageId': messageId}),
      );
    }
  }

  /// Handle message opened app
  void _handleMessageOpenedApp(RemoteMessage message) {
    _logger.i('Message opened app: ${message.messageId}');

    final data = message.data;
    final chatId = data['chatId'] as String?;
    final messageId = data['messageId'] as String?;

    if (chatId != null && onNotificationTap != null) {
      onNotificationTap!(chatId, messageId);
    }
  }

  /// Handle local notification tap
  void _onNotificationResponse(NotificationResponse response) {
    if (response.payload != null) {
      final data = jsonDecode(response.payload!) as Map<String, dynamic>;
      final chatId = data['chatId'] as String?;
      final messageId = data['messageId'] as String?;

      if (chatId != null && onNotificationTap != null) {
        onNotificationTap!(chatId, messageId);
      }
    }
  }

  /// Show local notification
  Future<void> _showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'chat_messages',
      'Chat Messages',
      channelDescription: 'Notifications for new chat messages',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      enableLights: true,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      id,
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Get FCM token
  Future<String?> getToken() async {
    try {
      final token = await _firebaseService.messaging.getToken();
      _logger.i('FCM Token: $token');
      return token;
    } catch (e) {
      _logger.e('Error getting FCM token: $e');
      return null;
    }
  }

  /// Save FCM token to local storage
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PrefKeys.fcmToken, token);
  }

  /// Get saved FCM token
  Future<String?> getSavedToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(PrefKeys.fcmToken);
  }

  /// Update FCM token in Firestore
  Future<void> updateTokenInFirestore(String userId, String token) async {
    try {
      await _firebaseService.usersCollection.doc(userId).update({
        'fcmToken': token,
      });
      _logger.i('FCM token updated in Firestore for user: $userId');
    } catch (e) {
      _logger.e('Error updating FCM token: $e');
    }
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    await _firebaseService.messaging.subscribeToTopic(topic);
    _logger.i('Subscribed to topic: $topic');
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseService.messaging.unsubscribeFromTopic(topic);
    _logger.i('Unsubscribed from topic: $topic');
  }

  /// Delete FCM token
  Future<void> deleteToken() async {
    await _firebaseService.messaging.deleteToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(PrefKeys.fcmToken);
    _logger.i('FCM token deleted');
  }

  /// Listen to token refresh
  Stream<String> onTokenRefresh() {
    return _firebaseService.messaging.onTokenRefresh;
  }
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // This is called when the app is in background or terminated
  // You can perform background tasks here
  print('Background message received: ${message.messageId}');
}
