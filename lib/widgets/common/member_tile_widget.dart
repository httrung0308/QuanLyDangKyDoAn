import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import 'user_avatar_widget.dart';

// StatelessWidget: widget không có trạng thái
// MemberTileWidget hiển thị thông tin một thành viên trong nhóm
// Bao gồm avatar, tên, mã số sinh viên, vai trò và các nút hành động (nếu là trưởng nhóm)
class MemberTileWidget extends StatelessWidget {
  final UserModel user; // thông tin người dùng cần hiển thị
  final bool isLeader; // true nếu người này là trưởng nhóm
  final bool isCurrentUser; // true nếu đây là người dùng đang đăng nhập
  final bool currentUserIsLeader; // true nếu người dùng hiện tại là trưởng nhóm
  final VoidCallback? onKick; // hàm gọi khi nhấn nút xóa thành viên
  final VoidCallback?
  onTransfer; // hàm gọi khi nhấn nút chuyển quyền trưởng nhóm

  // Constructor với nhiều tham số tùy chọn có giá trị mặc định false
  const MemberTileWidget({
    super.key,
    required this.user,
    this.isLeader = false,
    this.isCurrentUser = false,
    this.currentUserIsLeader = false,
    this.onKick,
    this.onTransfer,
  });

  // build(): tạo ra hàng danh sách thành viên
  @override
  Widget build(BuildContext context) {
    // ListTile: layout chuẩn Material cho hàng danh sách
    return ListTile(
      // contentPadding: padding bên trong ListTile (thay thế padding mặc định)
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: UserAvatarWidget(
        avatarUrl: user.avatarUrl,
        displayName: user.displayName,
        size: 42,
      ),
      // title: Row chứa tên và nhãn "(bạn)" nếu là người dùng hiện tại
      title: Row(
        children: [
          Expanded(
            child: Text(
              user.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          // Chỉ hiện "(bạn)" nếu đây là người dùng đang đăng nhập
          if (isCurrentUser) ...[
            const SizedBox(width: 6),
            Text(
              '(bạn)',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ],
      ),
      // subtitle: mã sinh viên hoặc email nếu không có MSSV
      subtitle: Text(
        user.mssv.isNotEmpty ? user.mssv : user.email,
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
      ),
      // trailing: phần bên phải gồm badge vai trò và các nút hành động
      trailing: Row(
        // MainAxisSize.min: Row chỉ rộng bằng nội dung bên trong
        mainAxisSize: MainAxisSize.min,
        children: [
          // Badge hiển thị vai trò: "Trưởng nhóm" hoặc "Thành viên"
          _roleBadge(isLeader),
          // Chỉ hiện nút hành động nếu người dùng hiện tại là trưởng nhóm
          // và thành viên này không phải chính mình
          if (currentUserIsLeader && !isCurrentUser) ...[
            const SizedBox(width: 4),
            // IconButton: nút chỉ có icon, không có nhãn chữ
            // tooltip: text hiện khi người dùng giữ ngón tay trên nút
            IconButton(
              icon: const Icon(Icons.swap_horiz, size: 18),
              tooltip: 'Chuyển trưởng nhóm',
              color: Colors.blue[600],
              onPressed: onTransfer,
            ),
            // Nút xóa thành viên khỏi nhóm
            IconButton(
              icon: const Icon(Icons.person_remove, size: 18),
              tooltip: 'Xóa khỏi nhóm',
              color: Colors.red[600],
              onPressed: onKick,
            ),
          ],
        ],
      ),
    );
  }

  // _roleBadge: tạo badge nhỏ hiển thị vai trò của thành viên
  Widget _roleBadge(bool leader) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      // BoxDecoration: trang trí Container với màu nền và góc bo tròn
      decoration: BoxDecoration(
        // Trưởng nhóm: nền vàng nhạt; Thành viên: nền xanh nhạt
        color: leader ? Colors.amber[100] : Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        leader ? 'Trưởng nhóm' : 'Thành viên',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          // Trưởng nhóm: chữ vàng đậm; Thành viên: chữ xanh đậm
          color: leader ? Colors.amber[800] : Colors.blue[700],
        ),
      ),
    );
  }
}
