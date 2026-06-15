import 'package:flutter/material.dart';

// StatelessWidget: widget không có trạng thái
// StatusBadgeWidget hiển thị một badge (nhãn nhỏ) với màu sắc tương ứng trạng thái
// Ví dụ: "Chờ duyệt" (cam), "Đã duyệt" (xanh lá), "Từ chối" (đỏ)
class StatusBadgeWidget extends StatelessWidget {
  final String status; // chuỗi trạng thái (ví dụ: 'pending', 'approved', 'rejected')
  final double fontSize; // cỡ chữ của badge, mặc định 11

  const StatusBadgeWidget({
    super.key,
    required this.status,
    this.fontSize = 11,
  });

  // build(): tạo ra badge hiển thị trạng thái
  @override
  Widget build(BuildContext context) {
    // Lấy cấu hình màu sắc và nhãn tương ứng với trạng thái
    final config = _configFor(status);
    // Container: hộp có thể tùy chỉnh màu nền, bo góc và padding
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: config.background, // màu nền của badge
        // BorderRadius.circular(12): bo tròn góc nhiều → dạng "pill" (viên thuốc)
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        config.label, // nhãn hiển thị bằng tiếng Việt
        style: TextStyle(
          color: config.foreground, // màu chữ
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ── Status config map ──────────────────────────────────────────────────────

  // _configFor: hàm static (không cần tạo instance) ánh xạ trạng thái sang cấu hình màu
  // static: thuộc về class, không thuộc về instance → gọi trực tiếp StatusBadgeWidget._configFor()
  static _StatusConfig _configFor(String status) {
    // .toLowerCase(): chuyển về chữ thường để so sánh không phân biệt hoa/thường
    switch (status.toLowerCase()) {
      // Trạng thái đăng ký/duyệt
      case 'pending':
        return _StatusConfig(
          'Chờ duyệt',
          const Color(0xFFFFF3E0), // nền cam rất nhạt
          const Color(0xFFE65100), // chữ cam đậm
        );
      case 'approved':
        return _StatusConfig(
          'Đã duyệt',
          const Color(0xFFE8F5E9), // nền xanh lá nhạt
          const Color(0xFF2E7D32), // chữ xanh lá đậm
        );
      case 'rejected':
        return _StatusConfig(
          'Từ chối',
          const Color(0xFFFFEBEE), // nền đỏ rất nhạt
          const Color(0xFFC62828), // chữ đỏ đậm
        );
      case 'cancelled':
        return _StatusConfig(
          'Hủy',
          const Color(0xFFF5F5F5), // nền xám nhạt
          const Color(0xFF616161), // chữ xám trung
        );
      // Trạng thái nhóm
      case 'forming':
        return _StatusConfig(
          'Đang thành lập',
          const Color(0xFFE3F2FD), // nền xanh dương nhạt
          const Color(0xFF1565C0), // chữ xanh dương đậm
        );
      case 'registered':
        return _StatusConfig(
          'Đã đăng ký',
          const Color(0xFFE8F5E9),
          const Color(0xFF2E7D32),
        );
      case 'completed':
        return _StatusConfig(
          'Hoàn thành',
          const Color(0xFFE8EAF6), // nền tím nhạt
          const Color(0xFF283593), // chữ tím đậm
        );
      // Trạng thái slot/chỗ
      case 'available':
        return _StatusConfig(
          'Còn chỗ',
          const Color(0xFFE8F5E9),
          const Color(0xFF2E7D32),
        );
      case 'full':
        return _StatusConfig(
          'Đầy chỗ',
          const Color(0xFFFFEBEE),
          const Color(0xFFC62828),
        );
      case 'closed':
        return _StatusConfig(
          'Đã đóng',
          const Color(0xFFF5F5F5),
          const Color(0xFF616161),
        );
      case 'open':
        return _StatusConfig(
          'Đang mở',
          const Color(0xFFE8F5E9),
          const Color(0xFF2E7D32),
        );
      // Trạng thái công việc (task)
      case 'todo':
        return _StatusConfig(
          'Chưa làm',
          const Color(0xFFF5F5F5),
          const Color(0xFF616161),
        );
      case 'in_progress':
        return _StatusConfig(
          'Đang làm',
          const Color(0xFFFFF3E0),
          const Color(0xFFE65100),
        );
      case 'done':
        return _StatusConfig(
          'Xong',
          const Color(0xFFE8F5E9),
          const Color(0xFF2E7D32),
        );
      // Độ khó đề tài
      case 'easy':
        return _StatusConfig(
          'Dễ',
          const Color(0xFFE8F5E9),
          const Color(0xFF2E7D32),
        );
      case 'medium':
        return _StatusConfig(
          'Trung bình',
          const Color(0xFFFFF3E0),
          const Color(0xFFE65100),
        );
      case 'hard':
        return _StatusConfig(
          'Khó',
          const Color(0xFFFFEBEE),
          const Color(0xFFC62828),
        );
      // Vai trò người dùng
      case 'student':
        return _StatusConfig(
          'Sinh viên',
          const Color(0xFFE3F2FD),
          const Color(0xFF1565C0),
        );
      case 'lecturer':
        return _StatusConfig(
          'Giảng viên',
          const Color(0xFFE8EAF6),
          const Color(0xFF283593),
        );
      case 'admin':
        return _StatusConfig(
          'Quản trị',
          const Color(0xFFFCE4EC),
          const Color(0xFFC62828),
        );
      case 'custom':
        return _StatusConfig(
          'Tự chọn',
          const Color(0xFFF3E5F5), // nền tím hồng nhạt
          const Color(0xFF6A1B9A), // chữ tím đậm
        );
      default:
        // Trường hợp không khớp: hiển thị chuỗi status gốc với màu xám
        return _StatusConfig(
          status,
          const Color(0xFFF5F5F5),
          const Color(0xFF616161),
        );
    }
  }
}

// _StatusConfig: class private lưu trữ cấu hình hiển thị của một trạng thái
// Tiền tố _ làm cho class này chỉ dùng được trong file này
class _StatusConfig {
  final String label; // nhãn hiển thị tiếng Việt
  final Color background; // màu nền badge
  final Color foreground; // màu chữ badge

  // const constructor: có thể tạo instance tại compile time (hiệu quả hơn)
  const _StatusConfig(this.label, this.background, this.foreground);
}
