import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_constants.dart';
import '../utils/app_routes.dart';
import 'local_notification_service.dart';
import 'user_service.dart';

class MessagingService {
  MessagingService._();
  static final MessagingService instance = MessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  StreamSubscription<String>? _tokenSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSub;
  static const String _pushEnabledKey = 'push_notifications_enabled';

  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  Future<String?> getToken() async => _messaging.getToken();

  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  Stream<RemoteMessage> get onMessage => FirebaseMessaging.onMessage;

  Stream<RemoteMessage> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp;

  Future<bool> isPushEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_pushEnabledKey) ?? true;
  }

  Future<void> setPushEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pushEnabledKey, enabled);
  }

  Future<void> setup() async {
    await requestPermission();
    await LocalNotificationService.instance.initialize();
    await LocalNotificationService.instance.requestPermissions();

    final token = await getToken();
    if (token != null) {
      debugPrint('[MessagingService] FCM token: $token');
    }

    _tokenSub = onTokenRefresh.listen((token) async {
      debugPrint('[MessagingService] Token refreshed: $token');
      try {
        await UserService.instance.updateFcmToken(token);
      } catch (e) {
        debugPrint('[MessagingService] Failed to save FCM token: $e');
      }
    });

    _onMessageSub = FirebaseMessaging.onMessage.listen((message) async {
      if (!await isPushEnabled()) return;
      await LocalNotificationService.instance.showForegroundNotification(
        message,
      );
    });

    _onMessageOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((
      message,
    ) {
      _handleNotificationTap(message);
    });
  }

  void dispose() {
    _tokenSub?.cancel();
    _onMessageSub?.cancel();
    _onMessageOpenedAppSub?.cancel();
  }

  Future<void> saveTokenToFirestore(String userId) async {
    final token = await getToken();
    if (token != null) {
      await saveTokenToBackend(token);
    }
  }

  Future<void> saveTokenToBackend(String token) async {
    try {
      await UserService.instance.updateFcmToken(token);
    } catch (e) {
      debugPrint('[MessagingService] Failed to save token to backend: $e');
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    final data = message.data;
    if (data['type'] == AppConstants.notificationTypeFriendRequestReceived) {
      AppRoutes.navigatorKey.currentState?.pushNamed(
        AppConstants.routeFriendList,
        arguments: 1,
      );
      return;
    }

    final route = data['route'] as String?;
    if (route != null) {
      AppRoutes.navigatorKey.currentState?.pushNamed(route);
    }
  }
}

@pragma('vm:entry-point')
Future<void> _onBackgroundMessage(RemoteMessage message) async {
  debugPrint('[MessagingService] Background message: ${message.messageId}');
}
