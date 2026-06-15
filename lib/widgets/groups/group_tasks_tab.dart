import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/user_service.dart';
import '../../utils/app_constants.dart';
import '../../models/task_model.dart';
import '../common/task_card_widget.dart';

// StatefulWidget: widget có trạng thái nội bộ
// GroupTasksTab hiển thị danh sách công việc của nhóm với bộ lọc theo trạng thái
// Cần StatefulWidget vì _filter thay đổi khi người dùng chọn chip lọc
class GroupTasksTab extends StatefulWidget {
  final GroupModel group; // thông tin nhóm, dùng để lấy công việc tương ứng

  const GroupTasksTab({super.key, required this.group});

  @override
  State<GroupTasksTab> createState() => _GroupTasksTabState();
}

// _GroupTasksTabState: quản lý trạng thái của GroupTasksTab
class _GroupTasksTabState extends State<GroupTasksTab> {
  // _filter: bộ lọc hiện tại đang được chọn, mặc định là "Tất cả"
  String _filterStatus = 'all';
  List<UserModel> _groupMembers = [];
  bool _loadingMembers = false;

  // static const: hằng số cấp class, không thể thay đổi
  // Danh sách các tùy chọn bộ lọc hiển thị trong thanh chip
  static const _filters = [('all', 'Tất cả'), ('todo', 'Cần làm'), ('in_progress', 'Đang làm'), ('done', 'Hoàn thành')];

  @override
  void initState() {
    super.initState();
    _loadGroupMembers();
    // Load tasks for this group
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().loadTasks(widget.group.id);
    });
  }

  Future<void> _loadGroupMembers() async {
    if (widget.group.memberIds.isEmpty) return;
    setState(() => _loadingMembers = true);
    try {
      final members = await UserService.instance.getUsersByIds(widget.group.memberIds);
      setState(() {
        _groupMembers = members;
        _loadingMembers = false;
      });
    } catch (e) {
      setState(() => _loadingMembers = false);
    }
  }

  List<TaskModel> _getFilteredTasks(List<TaskModel> tasks) {
    switch (_filterStatus) {
      case 'todo':
        return tasks.where((t) => t.isTodo).toList();
      case 'in_progress':
        return tasks.where((t) => t.isInProgress).toList();
      case 'done':
        return tasks.where((t) => t.isDone).toList();
      default:
        return tasks;
    }
  }

  // build(): tạo giao diện tab công việc
  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<UserProvider>().currentUser;
    final currentUserId = currentUser?.id ?? '';

    return Stack(
      children: [
        // Column: xếp thanh lọc và danh sách task theo chiều dọc
        Column(
          children: [
            // Thanh chip lọc nằm ngang
            _buildFilterBar(),
            // Expanded: danh sách task chiếm hết không gian còn lại
            Expanded(
              child: _loadingMembers
                  ? const Center(child: CircularProgressIndicator())
                  : Consumer<TaskProvider>(
                      builder: (context, provider, _) {
                        final tasks = _getFilteredTasks(provider.tasks);
                        if (tasks.isEmpty) {
                          return Center(
                            child: Text(
                              'Không có công việc nào',
                              style: TextStyle(color: Colors.grey[500]),
                            ),
                          );
                        }
                        return ListView.builder(
                          // padding dưới 80px để nội dung không bị FAB che khuất
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: tasks.length,
                          itemBuilder: (context, i) => TaskCardWidget(
                            task: tasks[i],
                            assignees: _groupMembers,
                            currentUserId: currentUserId,
                            onToggleComplete: (taskId, newStatus) {
                              provider.updateStatus(taskId, newStatus);
                            },
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppConstants.routeTaskDetail,
                              arguments: {'task': tasks[i], 'group': widget.group},
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        // Positioned: đặt FAB tại vị trí cố định trong Stack (dưới phải)
        Positioned(
          bottom: 16,
          right: 16,
          // FloatingActionButton.extended: FAB có cả icon và nhãn chữ
          child: FloatingActionButton.extended(
            heroTag: null,
            onPressed: () => Navigator.pushNamed(
              context,
              AppConstants.routeTaskForm,
              // arguments: truyền GroupModel (không phải ID) để route handler dùng được
              arguments: widget.group,
            ),
            icon: const Icon(Icons.add),
            label: const Text('Thêm công việc'),
          ),
        ),
      ],
    );
  }

  // _buildFilterBar: tạo thanh chip lọc cuộn ngang
  Widget _buildFilterBar() {
    return SizedBox(
      height: 52,
      // ListView cuộn ngang chứa các FilterChip
      child: ListView(
        scrollDirection: Axis.horizontal, // cuộn theo chiều ngang
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        // .map(): chuyển mỗi tên bộ lọc thành một FilterChip widget
        // .toList(): chuyển Iterable thành List (bắt buộc cho children)
        children: _filters
            .map(
              (f) => Padding(
                padding: const EdgeInsets.only(right: 8),
                // FilterChip: chip có thể chọn/bỏ chọn
                child: FilterChip(
                  label: Text(
                    f.$2,
                    style: TextStyle(
                      color: _filterStatus == f.$1 ? Colors.white : Colors.black,
                    ),
                  ),
                  backgroundColor: Colors.grey[300],
                  selectedColor: Colors.blue,
                  // selected: chip này đang được chọn không?
                  selected: _filterStatus == f.$1,
                  // (_): bỏ qua tham số bool, cập nhật _filter và rebuild UI
                  onSelected: (_) => setState(() => _filterStatus = f.$1),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
