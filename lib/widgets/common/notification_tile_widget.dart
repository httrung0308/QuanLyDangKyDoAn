import 'package:flutter/material.dart';
import '../../models/notification_model.dart';

// StatelessWidget: widget không có trạng thái
// NotificationTileWidget hiển thị một thông báo trong danh sách thông báo
// Có thể phân biệt thông báo chưa đọc/đã đọc qua màu nền và chấm tròn
class NotificationTileWidget extends StatelessWidget {
  final NotificationModel notification; // dữ liệu thông báo cần hiển thị
  final VoidCallback? onTap; // hàm gọi khi nhấn vào thông báo
  final VoidCallback? onDismiss; // hàm gọi khi vuốt để xóa (chưa dùng ở đây)

  const NotificationTileWidget({
    super.key,
    required this.notification,
    this.onTap,
    this.onDismiss,
  });

  // getter _icon: thuộc tính tính toán trả về icon phù hợp với loại thông báo
  // get: không cần gọi như hàm, dùng như thuộc tính (this._icon thay vì this._icon())
  IconData get _icon {
    // switch-case: phân nhánh theo loại thông báo
    switch (notification.type) {
      case 'FRIEND_REQUEST_RECEIVED':
        return Icons.person_add_alt_1_outlined;
      case 'group_invite':
        return Icons.group_add_outlined; // mời vào nhóm
      case 'registration':
        return Icons.assignment_ind_outlined; // đăng ký đề tài
      case 'task':
        return Icons.task_outlined; // công việc mới
      case 'chat':
        return Icons.chat_bubble_outline; // tin nhắn
      default:
        return Icons.notifications_outlined; // thông báo chung
    }
  }

  // _iconColor: trả về màu icon phù hợp với loại thông báo
  Color _iconColor(BuildContext context) {
    switch (notification.type) {
      case 'FRIEND_REQUEST_RECEIVED':
        return Colors.blue;
      case 'group_invite':
        return Colors.blue;
      case 'registration':
        return Colors.green;
      case 'task':
        return Colors.orange;
      case 'chat':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  // getter _timeAgo: tính thời gian tương đối từ lúc thông báo được tạo
  // Ví dụ: "2 giờ trước", "Hôm qua", "3 ngày trước"
  String get _timeAgo {
    if (notification.createdAt.isEmpty) return '';
    try {
      // DateTime.parse: chuyển chuỗi ISO thành đối tượng DateTime
      final dt = DateTime.parse(notification.createdAt);
      // DateTime.now().difference(dt): tính khoảng thời gian từ dt đến hiện tại
      final diff = DateTime.now().difference(dt);
      // Phân nhánh theo số ngày/giờ/phút
      if (diff.inDays > 1) return '${diff.inDays} ngày trước';
      if (diff.inDays == 1) return 'Hôm qua';
      if (diff.inHours > 0) return '${diff.inHours} giờ trước';
      return '${diff.inMinutes} phút trước';
    } catch (_) {
      // Nếu parse thất bại, trả về chuỗi gốc
      return notification.createdAt;
    }
  }

  // build(): tạo ra giao diện một hàng thông báo
  @override
  Widget build(BuildContext context) {
    // Kiểm tra thông báo có chưa đọc không
    final unread = notification.isUnread;
    // Container bao ngoài để đặt màu nền cho thông báo chưa đọc
    return Container(
      // Nếu chưa đọc: nền xanh rất nhạt (withAlpha(15)); đã đọc: không có màu nền
      color: unread ? Colors.blue.withAlpha(15) : null,
      // ListTile: layout chuẩn cho hàng danh sách
      child: ListTile(
        onTap: onTap,
        // leading: CircleAvatar là ảnh tròn, dùng làm nền icon thông báo
        leading: CircleAvatar(
          // Màu nền nhạt theo loại thông báo
          backgroundColor: _iconColor(context).withAlpha(30),
          // Icon loại thông báo đặt bên trong CircleAvatar
          child: Icon(_icon, color: _iconColor(context), size: 20),
        ),
        // Tiêu đề thông báo: đậm nếu chưa đọc, thường nếu đã đọc
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: unread ? FontWeight.w700 : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        // subtitle: Column chứa nội dung và thời gian
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nội dung thông báo, tối đa 2 dòng
            Text(
              notification.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 2),
            // Thời gian tương đối (ví dụ: "3 phút trước")
            Text(
              _timeAgo,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ],
        ),
        // trailing: chấm tròn xanh cho thông báo chưa đọc, null nếu đã đọc
        trailing: unread
            ? Container(
                width: 8,
                height: 8,
                // BoxDecoration với shape: BoxShape.circle → hình tròn
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        // isThreeLine: cho phép subtitle hiển thị đến 3 dòng
        isThreeLine: true,
      ),
    );
  }
}
