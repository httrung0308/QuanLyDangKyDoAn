import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../models/group_model.dart';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/common/confirm_dialog_actions.dart';
import '../../widgets/common/user_avatar_widget.dart';

// TaskDetailScreen: màn hình chi tiết công việc
class TaskDetailScreen extends StatefulWidget {
  final TaskModel task;
  final GroupModel? group;

  const TaskDetailScreen({super.key, required this.task, this.group});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  List<UserModel> _assignees = [];
  UserModel? _creator;
  bool _loading = true;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final ids = <String>{...widget.task.assigneeIds};
    if (widget.task.createdBy != null) {
      ids.add(widget.task.createdBy!);
    }

    if (ids.isEmpty) {
      setState(() => _loading = false);
      return;
    }

    try {
      final users = await UserService.instance.getUsersByIds(ids.toList());
      final usersById = {for (final user in users) user.id: user};
      final assigneeList = widget.task.assigneeIds
          .toSet()
          .map((id) => usersById[id])
          .whereType<UserModel>()
          .toList();
      final creator = users
          .where((u) => u.id == widget.task.createdBy)
          .firstOrNull;
      setState(() {
        _assignees = assigneeList;
        _creator = creator;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  String _formatDateTime(String? isoString) {
    if (isoString == null || isoString.isEmpty) return 'Chưa có';
    try {
      final dt = DateTime.parse(isoString);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return isoString;
    }
  }

  String _getPriorityLabel(String priority) {
    switch (priority) {
      case 'high':
        return 'Cao';
      case 'medium':
        return 'Trung bình';
      case 'low':
        return 'Thấp';
      default:
        return priority;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'todo':
        return 'Chưa làm';
      case 'in_progress':
        return 'Đang làm';
      case 'done':
        return 'Hoàn thành';
      default:
        return status;
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa công việc'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bạn có chắc muốn xóa công việc "${widget.task.title}" không?',
            ),
            const SizedBox(height: 20),
            ConfirmDialogActions(
              confirmText: 'Xóa',
              destructive: true,
              onCancel: () => Navigator.pop(ctx, false),
              onConfirm: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) await _deleteTask();
  }

  Future<void> _deleteTask() async {
    setState(() => _deleting = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final success = await context.read<TaskProvider>().deleteTask(
      widget.task.id,
    );
    if (!mounted) return;
    setState(() => _deleting = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(success ? 'Đã xóa công việc' : 'Không thể xóa công việc'),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
    if (success) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<UserProvider>().currentUser;
    final currentUserId = currentUser?.id ?? '';
    final isAssignee = widget.task.assigneeIds.contains(currentUserId);
    final isLeader = widget.group?.leaderId == currentUserId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết công việc'),
        actions: [
          if (isLeader)
            IconButton(
              tooltip: 'Xóa công việc',
              onPressed: _deleting ? null : _confirmDelete,
              icon: _deleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tiêu đề
                  Text(
                    widget.task.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Trạng thái & Độ ưu tiên
                  Row(
                    children: [
                      _buildBadge(
                        _getStatusLabel(widget.task.status),
                        _getStatusColor(widget.task.status),
                        Colors.white,
                      ),
                      const SizedBox(width: 8),
                      _buildBadge(
                        'Ưu tiên: ${_getPriorityLabel(widget.task.priority)}',
                        _getPriorityColor(widget.task.priority).withAlpha(30),
                        _getPriorityColor(widget.task.priority),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Mô tả
                  if (widget.task.description.isNotEmpty) ...[
                    const Text(
                      'Mô tả',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(widget.task.description),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Người thực hiện
                  const Text(
                    'Người thực hiện',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  if (_assignees.isEmpty)
                    const Text(
                      'Chưa có người được giao',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _assignees
                          .map(
                            (u) => Chip(
                              backgroundColor: Colors.grey[300],
                              avatar: UserAvatarWidget(
                                avatarUrl: u.avatarUrl,
                                displayName: u.displayName,
                                size: 24,
                              ),
                              label: Text(
                                u.displayName,
                                style: const TextStyle(color: Colors.black),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  const SizedBox(height: 24),

                  // Hạn chót
                  const Text(
                    'Hạn chót',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDateTime(widget.task.dueDate),
                        style: TextStyle(
                          color: _isOverdue ? Colors.red : Colors.grey[700],
                          fontWeight: _isOverdue
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                      if (_isOverdue) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Quá hạn',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Người tạo
                  const Text(
                    'Người tạo',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      UserAvatarWidget(
                        avatarUrl: _creator?.avatarUrl,
                        displayName: _creator?.displayName ?? '',
                        size: 40,
                      ),
                      const SizedBox(width: 8),
                      Text(_creator?.displayName ?? 'Không xác định'),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Thời gian tạo
                  const Text(
                    'Thời gian tạo',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDateTime(
                          widget.task.createdAt?.toIso8601String(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Ghi chú cho thành viên
                  if (isAssignee && !widget.task.isDone)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue[700]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Bạn là người được giao công việc này. Nhấn vào ô checkbox trên thẻ công việc để đánh dấu hoàn thành.',
                              style: TextStyle(color: Colors.blue[800]),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  bool get _isOverdue {
    if (widget.task.dueDate.isEmpty) return false;
    try {
      final due = DateTime.parse(widget.task.dueDate);
      return due.isBefore(DateTime.now()) && !widget.task.isDone;
    } catch (e) {
      return false;
    }
  }

  Widget _buildBadge(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'todo':
        return Colors.grey;
      case 'in_progress':
        return Colors.orange;
      case 'done':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
