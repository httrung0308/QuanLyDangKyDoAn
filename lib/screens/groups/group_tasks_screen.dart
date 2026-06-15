import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/user_service.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/task_card_widget.dart';

// GroupTasksScreen: màn hình quản lý công việc của nhóm với bộ lọc trạng thái
class GroupTasksScreen extends StatefulWidget {
  final GroupModel? group;

  const GroupTasksScreen({super.key, this.group});

  @override
  State<GroupTasksScreen> createState() => _GroupTasksScreenState();
}

class _GroupTasksScreenState extends State<GroupTasksScreen> {
  List<UserModel> _groupMembers = [];

  // Lấy groupId từ route arguments hoặc từ group prop
  String get _groupId {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is GroupModel) return args.id;
    if (widget.group != null) return widget.group!.id;
    return '';
  }

  GroupModel? get _group {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is GroupModel) return args;
    return widget.group;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load tasks ngay khi screen được khởi tạo
    final groupId = _groupId;
    if (groupId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<TaskProvider>().loadTasks(groupId);
      });
    }
    _loadGroupMembers();
  }

  Future<void> _loadGroupMembers() async {
    final group = _group;
    if (group == null || group.memberIds.isEmpty) return;
    try {
      final members = await UserService.instance.getUsersByIds(group.memberIds);
      setState(() => _groupMembers = members);
    } catch (e) {
      // ignore errors, members will stay empty
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Công việc - $_groupName'),
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(child: _buildTaskList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        onPressed: () {
          final args = ModalRoute.of(context)?.settings.arguments;
          final group = args is GroupModel ? args : widget.group;
          Navigator.pushNamed(
            context,
            AppConstants.routeTaskForm,
            arguments: group,
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String get _groupName {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is GroupModel) return args.name;
    if (widget.group != null) return widget.group!.name;
    return '';
  }

  // _buildFilterChips: hàng chip lọc cuộn ngang
  Widget _buildFilterChips() {
    final chips = [
      ('all', 'Tất cả'),
      ('todo', 'Cần làm'),
      ('in_progress', 'Đang làm'),
      ('done', 'Hoàn thành'),
    ];

    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: chips.map((e) {
                final selected = provider.filterStatus == e.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(e.$2),
                    selected: selected,
                    onSelected: (_) => provider.setFilter(e.$1),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  // _buildTaskList: hiển thị danh sách task hoặc empty state
  Widget _buildTaskList() {
    final currentUser = context.watch<UserProvider>().currentUser;
    final currentUserId = currentUser?.id ?? '';

    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(provider.error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => provider.loadTasks(_groupId),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        }

        final tasks = provider.filteredTasks;

        if (tasks.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.task_outlined,
            title: 'Không có công việc nào',
            subtitle: 'Tạo công việc mới bằng nút "+".',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 80),
          itemCount: tasks.length,
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: TaskCardWidget(
              task: tasks[i],
              assignees: _groupMembers,
              currentUserId: currentUserId,
              onToggleComplete: (taskId, newStatus) {
                provider.updateStatus(taskId, newStatus);
              },
              onTap: () => Navigator.pushNamed(
                context,
                AppConstants.routeTaskDetail,
                arguments: {'task': tasks[i], 'group': _group},
              ),
            ),
          ),
        );
      },
    );
  }
}
