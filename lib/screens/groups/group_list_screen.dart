import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/group_card_widget.dart';
import '../../widgets/common/shimmer_loading_widget.dart';

// GroupListScreen: danh sách nhóm của user hiện tại, tải từ Firestore
// StatefulWidget để trigger load trong initState
class GroupListScreen extends StatefulWidget {
  const GroupListScreen({super.key});

  @override
  State<GroupListScreen> createState() => _GroupListScreenState();
}

class _GroupListScreenState extends State<GroupListScreen> {
  String? _lastUserId;

  // didChangeDependencies: Provider.of (listen=true) đăng ký dependency →
  // Flutter gọi lại mỗi khi UserProvider notifyListeners(),
  // giải quyết race condition khi user chưa load lúc initState chạy.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userId = Provider.of<UserProvider>(context).currentUser?.id;
    if (userId != null && userId.isNotEmpty && userId != _lastUserId) {
      _lastUserId = userId;
      // addPostFrameCallback: tránh gọi notifyListeners trong build cycle
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadGroups();
      });
    }
  }

  Future<void> _loadGroups() async {
    final userId = context.read<UserProvider>().currentUser?.id ?? '';
    await context.read<GroupProvider>().loadMyGroups(userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nhóm của tôi')),
      body: Consumer<GroupProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const ShimmerLoadingList(itemCount: 4, itemHeight: 100);
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    provider.error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _loadGroups,
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          final groups = provider.myGroups;

          if (groups.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.group_outlined,
              title: 'Chưa có nhóm nào',
              subtitle: 'Tạo nhóm mới hoặc tham gia nhóm có sẵn.',
              actionLabel: 'Tạo nhóm',
              onAction: () =>
                  Navigator.pushNamed(context, AppConstants.routeGroupCreate),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadGroups,
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: groups.length,
              itemBuilder: (context, index) => GroupCardWidget(
                group: groups[index],
                onTap: () => Navigator.pushNamed(
                  context,
                  AppConstants.routeGroupDetail,
                  arguments: groups[index],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: Consumer<GroupProvider>(
        builder: (context, provider, _) {
          final hasGroups = provider.myGroups.isNotEmpty;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 160,
                child: FloatingActionButton.extended(
                  heroTag: null,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppConstants.routeGroupJoin),
                  tooltip: 'Tham gia nhóm',
                  label: const Text('Tham gia nhóm'),
                ),
              ),
              if (hasGroups) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: 160,
                  child: FloatingActionButton.extended(
                    heroTag: null,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppConstants.routeGroupCreate,
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Tạo nhóm'),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
