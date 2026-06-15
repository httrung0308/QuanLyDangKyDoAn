import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../utils/app_constants.dart';
import '../utils/app_routes.dart';

// LocalNotificationService: hiển thị thông báo in-app khi app đang foreground
// Dùng flutter_local_notifications package
class LocalNotificationService {
  LocalNotificationService._();
  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  // initialize: khởi tạo plugin, tạo notification channel (Android)
  Future<void> initialize() async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Tạo notification channel cho Android
    await _createNotificationChannel();
    _isInitialized = true;
  }

  // _createNotificationChannel: Android notification channel
  Future<void> _createNotificationChannel() async {
    const channel = AndroidNotificationChannel(
      'high_importance_channel',
      'Thông báo quan trọng',
      description: 'Kênh thông báo quan trọng cho ứng dụng',
      importance: Importance.high,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  // _onNotificationTapped: xử lý khi user nhấn vào notification
  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload == AppConstants.notificationPayloadFriendRequests) {
      AppRoutes.navigatorKey.currentState?.pushNamed(
        AppConstants.routeFriendList,
        arguments: 1,
      );
      return;
    }
    if (payload != null && payload.isNotEmpty) {
      AppRoutes.navigatorKey.currentState?.pushNamed(payload);
    }
  }

  // showForegroundNotification: hiển thị notification khi app đang mở
  Future<void> showForegroundNotification(RemoteMessage message) async {
    final title =
        message.notification?.title ?? message.data['title'] ?? 'Thông báo';
    final body = message.notification?.body ?? message.data['body'] ?? '';
    final payload =
        message.data['type'] ==
            AppConstants.notificationTypeFriendRequestReceived
        ? AppConstants.notificationPayloadFriendRequests
        : message.data['route'] ?? '';

    const androidDetails = AndroidNotificationDetails(
      'high_importance_channel',
      'Thông báo quan trọng',
      channelDescription: 'Kênh thông báo quan trọng cho ứng dụng',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      message.hashCode,
      title,
      body,
      details,
      payload: payload,
    );
  }

  // requestPermissions: yêu cầu quyền notification (iOS)
  Future<bool> requestPermissions() async {
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final iosImpl = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final granted =
        await androidImpl?.requestNotificationsPermission() ?? false;
    await iosImpl?.requestPermissions(alert: true, badge: true, sound: true);
    return granted;
  }
}
