import 'package:flutter/widgets.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';
import '../services/cache_storage_service.dart';

// NotificationProvider: quản lý thông báo người dùng từ REST backend
class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  int? _unreadCount;
  bool _isLoading = false;
  String? _error;

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get unreadCount =>
      _unreadCount ?? _notifications.where((n) => n.isUnread).length;

  Future<void> load(String userId) async {
    if (userId.isEmpty) return;
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    try {
      // Try cache first for fast display
      final cached = await CacheStorageService.instance
          .getCachedNotifications();
      if (cached.isNotEmpty) {
        _notifications = cached;
        WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
      }
      // Then fetch fresh from REST backend
      final page = await NotificationService.instance.getNotifications(
        userId,
        size: 100,
      );
      _notifications = page.content;
      _unreadCount = await NotificationService.instance.getUnreadCount(userId);
      await CacheStorageService.instance.cacheNotifications(_notifications);
    } catch (e) {
      _error = 'Không thể tải thông báo';
    }
    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // sync: pull-to-refresh - fetch fresh data from REST backend
  Future<void> sync(String userId) async {
    try {
      final page = await NotificationService.instance.getNotifications(
        userId,
        size: 100,
      );
      _notifications = page.content;
      _unreadCount = await NotificationService.instance.getUnreadCount(userId);
      await CacheStorageService.instance.cacheNotifications(_notifications);
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    } catch (e) {
      debugPrint('[NotificationProvider] sync error: $e');
    }
  }

  Future<void> reload(String userId) => load(userId);

  Future<void> loadUnreadCount(String userId) async {
    if (userId.isEmpty) return;
    try {
      _unreadCount = await NotificationService.instance.getUnreadCount(userId);
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    } catch (e) {
      debugPrint('[NotificationProvider] loadUnreadCount error: $e');
    }
  }

  // markAsRead: đánh dấu đã đọc + đồng bộ REST backend
  Future<void> markAsRead(String notificationId) async {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx == -1) return;
    final wasUnread = _notifications[idx].isUnread;
    _notifications[idx].markAsRead();
    if (wasUnread && _unreadCount != null) {
      final nextCount = _unreadCount! - 1;
      _unreadCount = nextCount < 0 ? 0 : nextCount;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    await NotificationService.instance.markAsRead(
      _notifications[idx].userId,
      notificationId,
    );
  }

  // markAllRead: đánh dấu tất cả đã đọc + đồng bộ REST backend
  Future<void> markAllRead() async {
    if (_notifications.isEmpty) return;
    final userId = _notifications.first.userId;
    await NotificationService.instance.markAllAsRead(userId, _notifications);
    _unreadCount = 0;
    _notifications = _notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // deleteNotification: xóa thông báo khỏi REST backend
  Future<void> deleteNotification(String notificationId) async {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx == -1) return;
    final userId = _notifications[idx].userId;
    final wasUnread = _notifications[idx].isUnread;
    await NotificationService.instance.deleteNotification(
      userId,
      notificationId,
    );
    _notifications.removeAt(idx);
    if (wasUnread && _unreadCount != null) {
      final nextCount = _unreadCount! - 1;
      _unreadCount = nextCount < 0 ? 0 : nextCount;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }
}
