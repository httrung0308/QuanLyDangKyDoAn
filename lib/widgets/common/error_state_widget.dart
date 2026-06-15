import 'package:flutter/material.dart';

// StatelessWidget: widget không có trạng thái, UI tĩnh
// ErrorStateWidget hiển thị màn hình lỗi khi có sự cố xảy ra
// Thường dùng khi gọi API thất bại hoặc tải dữ liệu không thành công
class ErrorStateWidget extends StatelessWidget {
  final String message; // thông điệp lỗi hiển thị cho người dùng
  // VoidCallback?: hàm gọi lại khi nhấn "Thử lại", null nếu không cần nút
  final VoidCallback? onRetry;

  // Constructor với giá trị mặc định cho message
  const ErrorStateWidget({
    super.key,
    this.message = 'Da xay ra loi. Vui long thu lai.',
    this.onRetry,
  });

  // build(): tạo ra giao diện hiển thị trạng thái lỗi
  @override
  Widget build(BuildContext context) {
    // Theme.of(context): lấy ThemeData để dùng màu sắc nhất quán với app
    final theme = Theme.of(context);

    // Center: căn giữa toàn bộ nội dung theo cả chiều ngang lẫn dọc
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        // Column: xếp icon, tiêu đề, mô tả và nút theo chiều dọc
        child: Column(
          // MainAxisSize.min: Column chỉ cao bằng tổng chiều cao các widget con
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon lỗi lớn 64px, màu error từ theme (thường là màu đỏ)
            Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            // Tiêu đề "Có lỗi xảy ra" với màu đỏ và chữ đậm
            Text(
              'Co loi xay ra',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            // Text: mô tả chi tiết lỗi, căn giữa, màu xám
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            // if (onRetry != null): chỉ hiện nút "Thử lại" khi có hàm xử lý
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              // OutlinedButton.icon: nút có viền và icon đi kèm
              // icon: Icon quay lại (refresh), label: Text "Thử lại"
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Thu lai'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
