import 'package:flutter/material.dart';

// PlaceholderScreen: màn hình tạm thời dùng cho các tính năng chưa xây dựng
// StatelessWidget vì chỉ hiển thị thông tin tĩnh — không có state thay đổi
// Dùng chung cho nhiều route khác nhau, tiêu đề và icon được tùy chỉnh qua constructor
class PlaceholderScreen extends StatelessWidget {
  // title: tiêu đề màn hình (hiện trong AppBar và body)
  final String title;
  // icon: icon minh họa — có giá trị mặc định là Icons.construction_outlined
  // this.icon = ...: named parameter với giá trị mặc định (optional parameter)
  final IconData icon;

  const PlaceholderScreen({
    super.key,
    required this.title, // bắt buộc phải truyền title
    this.icon = Icons.construction_outlined, // tùy chọn, mặc định là biểu tượng xây dựng
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar: thanh tiêu đề hiển thị tên màn hình
      appBar: AppBar(title: Text(title)),
      body: Center(
        // Column căn giữa với kích thước tối thiểu (không full height)
        child: Column(
          // MainAxisSize.min: Column thu nhỏ vừa nội dung, không kéo dài tối đa
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon lớn màu xám làm hình minh họa "đang xây dựng"
            Icon(icon, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              title,
              // Theme.of(context).textTheme: lấy typography từ theme ứng dụng
              // ?.copyWith(): toán tử ?. tránh lỗi null; copyWith thay đổi một số thuộc tính
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Dang phat trien...',
              // bodySmall: kiểu chữ nhỏ hơn cho text phụ
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[400]),
            ),
          ],
        ),
      ),
    );
  }
}
