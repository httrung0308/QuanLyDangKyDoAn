import 'package:flutter/material.dart';

// StatelessWidget: widget không có trạng thái
// LoadingWidget hiển thị vòng xoay loading ở giữa màn hình
// Dùng khi đang tải dữ liệu từ server hoặc xử lý tác vụ nặng
class LoadingWidget extends StatelessWidget {
  // String?: message có thể null; nếu null thì chỉ hiện vòng xoay, không có text
  final String? message;

  // Constructor: message không bắt buộc (không có required)
  const LoadingWidget({super.key, this.message});

  // build(): tạo ra giao diện loading
  @override
  Widget build(BuildContext context) {
    // Center: căn giữa nội dung theo cả chiều ngang lẫn dọc
    return Center(
      child: Column(
        // MainAxisSize.min: Column co lại vừa đủ chứa các widget con
        mainAxisSize: MainAxisSize.min,
        children: [
          // CircularProgressIndicator: vòng tròn xoay không biết trước tiến độ
          // const: giá trị không thay đổi, Flutter tối ưu bộ nhớ
          const CircularProgressIndicator(),
          // if (message != null): chỉ thêm text nếu có thông điệp
          // ...[]: spread operator, giải nén list vào children
          if (message != null) ...[
            const SizedBox(height: 16),
            // Text: hiển thị thông điệp loading
            // message!: dấu ! khẳng định message không null (đã kiểm tra ở if)
            Text(
              message!,
              // Theme.of(context).textTheme.bodyMedium: lấy style chữ cỡ vừa từ theme
              // ?.copyWith(): ? tránh lỗi nếu style là null, copyWith ghi đè màu chữ
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
