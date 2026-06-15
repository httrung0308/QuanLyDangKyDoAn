import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

// StatelessWidget: widget không có trạng thái
// UserAvatarWidget hiển thị ảnh đại diện người dùng dạng tròn
// Nếu có URL ảnh → tải ảnh từ mạng; nếu không → hiển thị chữ viết tắt tên
class UserAvatarWidget extends StatelessWidget {
  // String?: avatarUrl có thể null (người dùng chưa đặt ảnh đại diện)
  final String? avatarUrl;
  final String displayName; // tên hiển thị, dùng để tạo chữ viết tắt
  final double size; // đường kính avatar (mặc định 40 pixel)
  // Color?: màu nền khi không có ảnh; null sẽ dùng màu primary từ theme
  final Color? backgroundColor;
  final ImageProvider? imageProvider;

  // Constructor với avatarUrl và backgroundColor tùy chọn
  const UserAvatarWidget({
    super.key,
    this.avatarUrl,
    required this.displayName,
    this.size = 40,
    this.backgroundColor,
    this.imageProvider,
  });

  // build(): tạo ra avatar tròn
  @override
  Widget build(BuildContext context) {
    // Theme.of(context): lấy theme hiện tại để dùng màu primary
    final theme = Theme.of(context);
    // ?? (null coalescing): dùng màu primary nếu backgroundColor là null
    final bgColor = backgroundColor ?? theme.colorScheme.primary;

    // Kiểm tra xem có URL ảnh hợp lệ không
    // != null && isNotEmpty: tránh trường hợp URL rỗng ""
    final hasUrl = avatarUrl != null && avatarUrl!.isNotEmpty;

    if (imageProvider != null) {
      return CircleAvatar(
        radius: size / 2,
        backgroundImage: imageProvider,
        backgroundColor: bgColor,
      );
    }

    // Nếu có URL ảnh, tải và hiển thị ảnh từ internet
    if (hasUrl) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: avatarUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (_, __) => _fallbackAvatar(bgColor),
          errorWidget: (_, __, ___) => _fallbackAvatar(bgColor),
        ),
      );
    }

    // Nếu không có ảnh, hiển thị CircleAvatar với chữ viết tắt tên
    return _fallbackAvatar(bgColor);
  }

  Widget _fallbackAvatar(Color bgColor) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: bgColor,
      child: Text(
        // Lấy chữ viết tắt từ tên hiển thị (ví dụ: "Nguyen Van An" → "NA")
        _initials(displayName),
        style: TextStyle(
          color: Colors.white,
          // Cỡ chữ tỉ lệ với kích thước avatar (36% đường kính)
          fontSize: size * 0.36,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// _initials: trích xuất tối đa 2 chữ cái viết tắt từ tên [name]
  /// Ví dụ: "Nguyen Van An" → "NA", "Alice" → "A", "" → "?"
  String _initials(String name) {
    // trim(): xóa khoảng trắng đầu/cuối; split(RegExp(r'\s+')): tách theo khoảng trắng
    final parts = name.trim().split(RegExp(r'\s+'));
    // Trả về "?" nếu tên rỗng
    if (parts.isEmpty) return '?';
    // Nếu chỉ có một từ, lấy chữ cái đầu (kiểm tra empty string để tránh RangeError)
    if (parts.length == 1) {
      if (parts.first.isEmpty) return '?';
      return parts.first[0].toUpperCase();
    }
    // Nếu có nhiều từ, lấy chữ đầu của từ đầu tiên và từ cuối cùng
    // toUpperCase(): chuyển thành chữ in hoa
    // Thêm guard cho empty string elements để tránh RangeError
    final first = parts.first.isEmpty ? '?' : parts.first[0];
    final last = parts.last.isEmpty ? '?' : parts.last[0];
    return '$first$last'.toUpperCase();
  }
}
