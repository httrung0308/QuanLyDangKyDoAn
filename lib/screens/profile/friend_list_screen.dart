import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/friendship_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/common/confirm_dialog_actions.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/friend_tile_widget.dart';

// FriendListScreen: friend management, requests and discovery.
class FriendListScreen extends StatefulWidget {
  final int initialTabIndex;

  const FriendListScreen({super.key, this.initialTabIndex = 0});

  @override
  State<FriendListScreen> createState() => _FriendListScreenState();
}

class _FriendListScreenState extends State<FriendListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 2),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = context.read<UserProvider>();
      if (userProvider.isLoggedIn && userProvider.currentUser != null) {
        context.read<FriendshipProvider>().initialize(
          userProvider.currentUser!.id,
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bạn bè'),
        actions: [
          Consumer<FriendshipProvider>(
            builder: (context, provider, _) => IconButton(
              tooltip: 'Tìm bạn',
              onPressed: provider.isLoading
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const _FriendSearchScreen(),
                      ),
                    ),
              icon: const Icon(Icons.person_add_alt_1_outlined),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Bạn bè'),
            Tab(text: 'Đã nhận'),
            Tab(text: 'Đã gửi'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [_FriendsTab(), _RequestsTab(), _SentRequestsTab()],
      ),
    );
  }
}

// _FriendsTab: display accepted friendships
class _FriendsTab extends StatelessWidget {
  const _FriendsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<FriendshipProvider>(
      builder: (context, provider, _) {
        final friendships = provider.friends;
        final currentUserId =
            context.read<UserProvider>().currentUser?.id ?? '';

        if (provider.isLoading && friendships.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (friendships.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.people_outline,
            title: 'Chưa có bạn bè nào',
            subtitle: 'Tìm kiếm và kết bạn với mọi người.',
          );
        }

        return ListView.separated(
          itemCount: friendships.length,
          separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
          itemBuilder: (_, i) {
            final friendship = friendships[i];
            final friend = provider.getFriendUser(friendship, currentUserId);
            if (friend == null) {
              return const ListTile(title: Text('Không thể tải người dùng'));
            }
            return FriendTileWidget(
              user: friend,
              actionLabel: 'Hủy kết bạn',
              actionColor: Colors.red,
              onAction: provider.isActingOn(friendship.id)
                  ? null
                  : () => _showUnfriendDialog(
                      context,
                      friendship.id,
                      friend.displayName,
                    ),
            );
          },
        );
      },
    );
  }

  void _showUnfriendDialog(
    BuildContext context,
    String friendshipId,
    String friendName,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hủy kết bạn'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bạn có chắc muốn hủy kết bạn với $friendName?'),
            const SizedBox(height: 20),
            ConfirmDialogActions(
              confirmText: 'Hủy kết bạn',
              destructive: true,
              onCancel: () => Navigator.pop(ctx),
              onConfirm: () {
                Navigator.pop(ctx);
                _removeFriend(context, friendshipId, friendName);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _removeFriend(
    BuildContext context,
    String friendshipId,
    String friendName,
  ) async {
    try {
      await context.read<FriendshipProvider>().removeFriend(friendshipId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã hủy kết bạn với $friendName')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: ${e.toString()}')));
      }
    }
  }
}

// _RequestsTab: display incoming friend requests
class _RequestsTab extends StatelessWidget {
  const _RequestsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<FriendshipProvider>(
      builder: (context, provider, _) {
        final pendingRequests = provider.pendingRequests;

        if (provider.isLoading && pendingRequests.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (pendingRequests.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.person_add_outlined,
            title: 'Không có lời mời nào',
            subtitle: 'Các lời kết bạn sẽ hiển thị ở đây.',
          );
        }

        return ListView.separated(
          itemCount: pendingRequests.length,
          separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
          itemBuilder: (_, i) {
            final request = pendingRequests[i];
            final sender = provider.getRequestSenderUser(request);
            if (sender == null) {
              return const ListTile(title: Text('Không thể tải người gửi'));
            }
            return PendingRequestTileWidget(
              user: sender,
              onDecline: provider.isActingOn(request.id)
                  ? null
                  : () => _declineRequest(context, request.id),
              onAccept: provider.isActingOn(request.id)
                  ? null
                  : () => _acceptRequest(context, request.id),
            );
          },
        );
      },
    );
  }

  void _acceptRequest(BuildContext context, String friendshipId) async {
    try {
      await context.read<FriendshipProvider>().acceptRequest(friendshipId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã chấp nhận lời mời kết bạn')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: ${e.toString()}')));
      }
    }
  }

  void _declineRequest(BuildContext context, String friendshipId) async {
    try {
      await context.read<FriendshipProvider>().declineRequest(friendshipId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã từ chối lời mời kết bạn')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: ${e.toString()}')));
      }
    }
  }
}

class _SentRequestsTab extends StatelessWidget {
  const _SentRequestsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<FriendshipProvider>(
      builder: (context, provider, _) {
        final requests = provider.sentRequests;
        if (provider.isLoading && requests.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (requests.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.outbox_outlined,
            title: 'Chưa gửi lời mời nào',
            subtitle: 'Tìm bạn mới để gửi lời mời kết bạn.',
          );
        }
        return ListView.separated(
          itemCount: requests.length,
          separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
          itemBuilder: (_, index) {
            final request = requests[index];
            final receiver = provider.getRequestReceiverUser(request);
            if (receiver == null) {
              return const ListTile(title: Text('Không thể tải người nhận'));
            }
            return PendingRequestTileWidget(
              user: receiver,
              isIncoming: false,
              onDecline: provider.isActingOn(request.id)
                  ? null
                  : () => _cancelRequest(context, request.id),
            );
          },
        );
      },
    );
  }

  Future<void> _cancelRequest(BuildContext context, String requestId) async {
    try {
      await context.read<FriendshipProvider>().cancelRequest(requestId);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã hủy lời mời kết bạn')));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể hủy lời mời kết bạn')),
        );
      }
    }
  }
}

class _FriendSearchScreen extends StatefulWidget {
  const _FriendSearchScreen();

  @override
  State<_FriendSearchScreen> createState() => _FriendSearchScreenState();
}

class _FriendSearchScreenState extends State<_FriendSearchScreen> {
  final _searchController = TextEditingController();
  String? _validationMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FriendshipProvider>().clearSearch();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.length < 2) {
      setState(() => _validationMessage = 'Nhập ít nhất 2 ký tự');
      context.read<FriendshipProvider>().clearSearch();
      return;
    }
    setState(() => _validationMessage = null);
    await context.read<FriendshipProvider>().searchUsers(query);
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<UserProvider>().currentUser?.id ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Tìm bạn')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                labelText: 'Tên, email hoặc MSSV',
                errorText: _validationMessage,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Tìm kiếm',
                  onPressed: _search,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ),
            ),
          ),
          Expanded(
            child: Consumer<FriendshipProvider>(
              builder: (context, provider, _) {
                if (provider.isSearching && provider.searchResults.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.searchResults.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.person_search_outlined,
                    title: 'Tìm người dùng',
                    subtitle: 'Nhập thông tin để gửi lời mời kết bạn.',
                  );
                }
                return ListView.separated(
                  itemCount:
                      provider.searchResults.length +
                      (provider.hasMoreSearchResults ? 1 : 0),
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 72),
                  itemBuilder: (_, index) {
                    if (index == provider.searchResults.length) {
                      return Center(
                        child: TextButton.icon(
                          onPressed: provider.isSearching
                              ? null
                              : provider.loadMoreSearchResults,
                          icon: provider.isSearching
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.expand_more),
                          label: const Text('Tải thêm'),
                        ),
                      );
                    }
                    final user = provider.searchResults[index];
                    final status = provider.friendshipStatusFor(
                      currentUserId,
                      user.id,
                    );
                    final sentRequest = provider.sentRequestTo(user.id);
                    return SearchResultTileWidget(
                      user: user,
                      friendshipStatus: status,
                      onSendRequest: provider.isSendingTo(user.id)
                          ? null
                          : () => _sendRequest(user.id),
                      onCancelRequest:
                          sentRequest == null ||
                              provider.isActingOn(sentRequest.id)
                          ? null
                          : () => _cancelRequest(sentRequest.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendRequest(String receiverId) async {
    try {
      await context.read<FriendshipProvider>().sendRequest(receiverId);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã gửi lời mời kết bạn')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể gửi lời mời kết bạn')),
        );
      }
    }
  }

  Future<void> _cancelRequest(String requestId) async {
    try {
      await context.read<FriendshipProvider>().cancelRequest(requestId);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã hủy lời mời kết bạn')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể hủy lời mời kết bạn')),
        );
      }
    }
  }
}
