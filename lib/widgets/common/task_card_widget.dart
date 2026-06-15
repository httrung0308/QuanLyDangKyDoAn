import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import 'status_badge_widget.dart';
import 'user_avatar_widget.dart';

// StatelessWidget: widget không có trạng thái
// TaskCardWidget hiển thị thẻ tóm tắt một công việc (task) trong nhóm
// Bao gồm: độ ưu tiên, tên, mô tả, người được giao, hạn nộp và trạng thái
class TaskCardWidget extends StatelessWidget {
  final TaskModel task; // dữ liệu công việc cần hiển thị
  final VoidCallback? onTap; // hàm gọi khi nhấn vào thẻ
  final List<UserModel>? assignees; // danh sách user được giao (null = dùng mock)
  final String? currentUserId; // user hiện tại để kiểm tra quyền hoàn thành
  final Function(String taskId, String newStatus)? onToggleComplete; // callback khi tick hoàn thành

  const TaskCardWidget({
    super.key,
    required this.task,
    this.onTap,
    this.assignees,
    this.currentUserId,
    this.onToggleComplete,
  });

  bool get _canToggleComplete {
    if (currentUserId == null || onToggleComplete == null) return false;
    // Chỉ assignee mới được tick hoàn thành công việc của mình
    return task.assigneeIds.contains(currentUserId);
  }

  // build(): tạo ra giao diện thẻ công việc
  @override
  Widget build(BuildContext context) {
    // Lấy danh sách đối tượng UserModel của những người được giao công việc
    final assigneeList = assignees
        ?.where((u) => task.assigneeIds.contains(u.id))
        .toList() ?? [];

    return Card(
      // InkWell: bắt sự kiện tap với hiệu ứng gợn sóng
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hàng đầu: checkbox, chấm độ ưu tiên, tên công việc, badge trạng thái
              Row(
                children: [
                  // Checkbox để tick hoàn thành - chỉ assignee mới được tick
                  if (_canToggleComplete)
                    Checkbox(
                      value: task.isDone,
                      onChanged: (val) {
                        onToggleComplete?.call(
                          task.id,
                          val == true ? 'done' : 'todo',
                        );
                      },
                    )
                  else if (task.isDone)
                    const Icon(Icons.check_circle, color: Colors.green, size: 24)
                  else
                    const Icon(Icons.radio_button_unchecked, color: Colors.grey, size: 24),
                  // Chấm tròn màu biểu thị mức độ ưu tiên (đỏ/cam/xanh)
                  _priorityDot(task.priority),
                  const SizedBox(width: 8),
                  // Expanded: Text tên công việc chiếm hết không gian còn lại
                  Expanded(
                    child: Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        decoration: task.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  // Badge trạng thái công việc (Chưa làm/Đang làm/Xong)
                  StatusBadgeWidget(status: task.status),
                ],
              ),
              // Chỉ hiển thị mô tả nếu có nội dung
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  task.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
              const SizedBox(height: 10),
              // Hàng dưới: avatar người được giao, badge ưu tiên, hạn nộp
              Row(
                children: [
                  // Hiển thị avatar của tối đa 3 người được giao công việc
                  // ...list.map(): spread kết quả map vào children
                  ...assigneeList
                      .take(3)
                      .map(
                        (u) => Padding(
                          // Khoảng cách nhỏ giữa các avatar
                          padding: const EdgeInsets.only(right: 4),
                          child: UserAvatarWidget(
                            avatarUrl: u.avatarUrl,
                            displayName: u.displayName,
                            size: 24,
                          ),
                        ),
                      ),
                  // Spacer: đẩy badge ưu tiên và hạn nộp sang phải
                  const Spacer(),
                  // Badge nhỏ hiển thị mức ưu tiên bằng màu sắc
                  _priorityBadge(task.priority),
                  const SizedBox(width: 8),
                  // Chỉ hiển thị hạn nộp nếu có
                  if (task.dueDate.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon lịch nhỏ
                        Icon(
                          Icons.calendar_today,
                          size: 12,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 3),
                        // Ngày hết hạn (định dạng dễ đọc)
                        Text(
                          _formatDueDate(task.dueDate),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // _priorityDot: tạo chấm tròn nhỏ màu theo mức độ ưu tiên
  Widget _priorityDot(String priority) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: _priorityColor(priority),
        // BoxShape.circle: tạo hình tròn (thay vì hình chữ nhật mặc định)
        shape: BoxShape.circle,
      ),
    );
  }

  // _priorityBadge: tạo badge nhỏ hiển thị mức ưu tiên bằng chữ và màu
  Widget _priorityBadge(String priority) {
    final color = _priorityColor(priority);
    final label = _priorityLabel(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        // withAlpha(30): màu nền rất nhạt cùng tông với màu chữ
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // _priorityColor: ánh xạ chuỗi ưu tiên sang màu sắc tương ứng
  Color _priorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red[600]!; // đỏ: ưu tiên cao
      case 'medium':
        return Colors.orange[600]!; // cam: ưu tiên trung bình
      case 'low':
        return Colors.green[600]!; // xanh: ưu tiên thấp
      default:
        return Colors.grey;
    }
  }

  // _priorityLabel: ánh xạ chuỗi ưu tiên sang nhãn hiển thị tiếng Việt
  String _priorityLabel(String priority) {
    switch (priority) {
      case 'high':
        return 'Cao';
      case 'medium':
        return 'TB'; // Trung bình, viết tắt để tiết kiệm không gian
      case 'low':
        return 'Thấp';
      default:
        return priority; // trả về chuỗi gốc nếu không khớp
    }
  }

  String _formatDueDate(String isoString) {
    if (isoString.isEmpty) return '';
    try {
      final dt = DateTime.parse(isoString);
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (e) {
      return isoString;
    }
  }
}
