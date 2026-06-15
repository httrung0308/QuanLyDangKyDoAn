import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../providers/user_provider.dart';
import '../../screens/groups/group_chat_screen.dart';
import '../../utils/app_constants.dart';
import '../../widgets/groups/group_documents_tab.dart';
import '../../widgets/groups/group_members_tab.dart';
import '../../widgets/groups/group_registration_tab.dart';
import '../../widgets/groups/group_tasks_tab.dart';

// GroupDetailScreen: màn hình chi tiết nhóm với 5 tab
// Dùng tab widgets từ widgets/groups/ để giữ file ngắn gọn
class GroupDetailScreen extends StatefulWidget {
  final GroupModel? group;

  const GroupDetailScreen({super.key, this.group});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  GroupModel get _group => widget.group!;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.group == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy thông tin nhóm')),
      );
    }

    final currentUserId = context.read<UserProvider>().currentUser?.id ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(_group.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Cài đặt nhóm',
            onPressed: () => Navigator.pushNamed(
              context,
              AppConstants.routeGroupSettings,
              arguments: _group,
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Thành viên'),
            Tab(text: 'Đăng ký'),
            Tab(text: 'Công việc'),
            Tab(text: 'Trò chuyện'),
            Tab(text: 'Tài liệu'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          GroupMembersTab(group: _group, currentUserId: currentUserId),
          GroupRegistrationTab(group: _group),
          GroupTasksTab(group: _group),
          GroupChatScreen(group: _group, embedded: true),
          GroupDocumentsTab(groupId: _group.id),
        ],
      ),
    );
  }
}
