import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/notification_provider.dart';
import '../../models/notification_model.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/notification_tile_widget.dart';
import '../../widgets/common/shimmer_loading_widget.dart';

// NotificationListScreen: màn hình danh sách thông báo
class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({super.key});

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    final userId = context.read<UserProvider>().currentUser?.id;
    if (userId != null) {
      context.read<NotificationProvider>().load(userId);
    }
  }

  void _markAllRead() {
    context.read<NotificationProvider>().markAllRead();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã đọc tất cả thông báo')));
  }

  bool _opensReceivedFriendRequests(String type) =>
      type == AppConstants.notificationTypeFriendRequestReceived;

  Future<void> _handleNotificationTap(
    BuildContext context,
    NotificationModel notification,
  ) async {
    final notificationProvider = context.read<NotificationProvider>();
    final uid = context.read<UserProvider>().currentUser?.id;

    await notificationProvider.markAsRead(notification.id);
    if (uid != null) {
      await notificationProvider.reload(uid);
    }
    if (!context.mounted) return;

    if (_opensReceivedFriendRequests(notification.type)) {
      Navigator.pushNamed(context, AppConstants.routeFriendList, arguments: 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();
    final notifications = notificationProvider.notifications;
    final unreadCount = notifications.where((n) => n.isUnread).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(unreadCount > 0 ? 'Thông báo ($unreadCount)' : 'Thông báo'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Đọc tất cả'),
            ),
        ],
      ),
      body: notificationProvider.isLoading
          ? const ShimmerLoadingList(itemCount: 5, itemHeight: 72)
          : notifications.isEmpty
          ? EmptyStateWidget(
              icon: Icons.notifications_none_outlined,
              title: 'Không có thông báo mới',
              subtitle: 'Các thông báo sẽ hiển thị tại đây.',
            )
          : RefreshIndicator(
              onRefresh: () async {
                final userId = context.read<UserProvider>().currentUser?.id;
                if (userId != null) {
                  await context.read<NotificationProvider>().reload(userId);
                }
              },
              child: ListView.separated(
                itemCount: notifications.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 72),
                itemBuilder: (_, i) {
                  final n = notifications[i];
                  return Dismissible(
                    key: Key(n.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 16),
                      color: Colors.red,
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                      ),
                    ),
                    onDismissed: (_) {
                      context.read<NotificationProvider>().deleteNotification(
                        n.id,
                      );
                    },
                    child: NotificationTileWidget(
                      notification: n,
                      onTap: () => _handleNotificationTap(context, n),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
