import 'package:flutter/material.dart';

// StatelessWidget: widget không có trạng thái, chỉ hiển thị UI tĩnh
// EmptyStateWidget hiển thị màn hình trống khi danh sách không có dữ liệu
// Ví dụ: "Chưa có nhóm nào", "Không có thông báo"
class EmptyStateWidget extends StatelessWidget {
  // IconData: kiểu dữ liệu đại diện cho một icon từ thư viện Material Icons
  final IconData icon; // icon lớn hiển thị ở giữa màn hình
  final String title; // tiêu đề thông báo trạng thái trống
  final String subtitle; // mô tả thêm, mặc định là chuỗi rỗng
  // String?: kiểu String có thể null (nullable), không bắt buộc truyền
  final String? actionLabel; // nhãn nút hành động, null nếu không cần nút
  // VoidCallback?: hàm gọi lại khi nhấn nút, null nếu không cần
  final VoidCallback? onAction;

  // Constructor với các tham số tùy chọn có giá trị mặc định
  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle = '',
    this.actionLabel,
    this.onAction,
  });

  // build(): tạo ra giao diện widget
  @override
  Widget build(BuildContext context) {
    // Theme.of(context): lấy ThemeData hiện tại của ứng dụng
    final theme = Theme.of(context);

    // Center: căn giữa widget con theo cả chiều ngang lẫn dọc
    return Center(
      // Padding: thêm khoảng cách xung quanh nội dung
      child: Padding(
        padding: const EdgeInsets.all(32),
        // Column: xếp các widget theo chiều dọc
        child: Column(
          // MainAxisSize.min: Column chỉ chiếm đúng không gian cần thiết
          // (không giãn ra hết chiều cao màn hình)
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon lớn 64px màu xám nhạt, làm hình minh họa trạng thái trống
            Icon(icon, size: 64, color: Colors.grey[400]),
            // SizedBox: tạo khoảng trống dọc 16 pixel
            const SizedBox(height: 16),
            // Text: tiêu đề trạng thái trống
            // theme.textTheme.titleMedium: kiểu chữ tiêu đề cỡ vừa từ theme
            // copyWith(): sao chép style và ghi đè một số thuộc tính
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.grey[700],
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            // if (subtitle.isNotEmpty): chỉ hiển thị phần mô tả nếu có nội dung
            // ...[]: spread operator, thêm từng phần tử trong list vào children
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
                textAlign: TextAlign.center,
              ),
            ],
            // Chỉ hiển thị nút nếu actionLabel và onAction đều không null
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              // FilledButton: nút có nền màu đặc (Material Design 3)
              // actionLabel!: dấu ! khẳng định giá trị không null (đã kiểm tra ở trên)
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
