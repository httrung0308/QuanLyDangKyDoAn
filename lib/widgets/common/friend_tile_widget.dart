import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import 'user_avatar_widget.dart';

// FriendTileWidget: displays a user in a list with an action button
// Used in friend list, search results, and request lists
class FriendTileWidget extends StatelessWidget {
  final UserModel user;
  final String actionLabel;
  final Color? actionColor;
  final VoidCallback? onAction;
  // Optional second action (e.g., accept/decline buttons)
  final Widget? trailing;

  const FriendTileWidget({
    super.key,
    required this.user,
    required this.actionLabel,
    this.actionColor,
    this.onAction,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: UserAvatarWidget(
        avatarUrl: user.avatarUrl,
        displayName: user.displayName,
        size: 42,
      ),
      title: Text(
        user.displayName,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        user.faculty.isNotEmpty ? user.faculty : user.email,
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing:
          trailing ??
          IconButton(
            tooltip: actionLabel,
            onPressed: onAction,
            color: actionColor ?? Theme.of(context).colorScheme.primary,
            icon: const Icon(Icons.person_remove_outlined),
          ),
    );
  }
}

// PendingRequestTileWidget: specialized tile for pending friend requests.
class PendingRequestTileWidget extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final bool isIncoming; // true = incoming request, false = sent request

  const PendingRequestTileWidget({
    super.key,
    required this.user,
    this.onAccept,
    this.onDecline,
    this.isIncoming = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: UserAvatarWidget(
        avatarUrl: user.avatarUrl,
        displayName: user.displayName,
        size: 42,
      ),
      title: Text(
        user.displayName,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        user.faculty.isNotEmpty ? user.faculty : user.email,
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: isIncoming
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Từ chối',
                  onPressed: onDecline,
                  color: Colors.red,
                  icon: const Icon(Icons.close),
                ),
                IconButton(
                  tooltip: 'Chấp nhận',
                  onPressed: onAccept,
                  color: Theme.of(context).colorScheme.primary,
                  icon: const Icon(Icons.check_circle_outline),
                ),
              ],
            )
          : IconButton(
              tooltip: 'Hủy lời mời',
              onPressed: onDecline,
              color: Colors.orange,
              icon: const Icon(Icons.close),
            ),
    );
  }
}

// SearchResultTileWidget: keeps trailing actions fixed-width for narrow screens.
class SearchResultTileWidget extends StatelessWidget {
  final UserModel user;
  final String
  friendshipStatus; // 'none', 'friends', 'pending_sent', 'pending_received'
  final VoidCallback? onSendRequest;
  final VoidCallback? onCancelRequest;

  const SearchResultTileWidget({
    super.key,
    required this.user,
    required this.friendshipStatus,
    this.onSendRequest,
    this.onCancelRequest,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: UserAvatarWidget(
        avatarUrl: user.avatarUrl,
        displayName: user.displayName,
        size: 42,
      ),
      title: Text(
        user.displayName,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        user.faculty.isNotEmpty ? user.faculty : user.email,
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: _buildTrailingAction(context),
    );
  }

  Widget _buildTrailingAction(BuildContext context) {
    switch (friendshipStatus) {
      case 'friends':
        return const Tooltip(
          message: 'Đã là bạn',
          child: Icon(Icons.people_alt_outlined, color: Colors.green),
        );
      case 'pending_sent':
        return IconButton(
          tooltip: 'Hủy lời mời',
          onPressed: onCancelRequest,
          color: Colors.orange,
          icon: const Icon(Icons.close),
        );
      case 'pending_received':
        return const Tooltip(
          message: 'Đã mời bạn',
          child: Icon(Icons.mark_email_unread_outlined, color: Colors.blue),
        );
      default:
        return IconButton(
          tooltip: 'Gửi lời mời kết bạn',
          onPressed: onSendRequest,
          icon: const Icon(Icons.person_add_alt_1_outlined),
        );
    }
  }
}
