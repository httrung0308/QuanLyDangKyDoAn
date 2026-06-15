import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/app_theme.dart';

/// StatCardWidget — tonal stat card với icon, số liệu và nhãn.
/// Dùng trong dashboard để hiển thị thống kê nhanh.
class StatCardWidget extends StatelessWidget {
  final IconData? icon;
  final String count;
  final String label;
  final Color? color;

  const StatCardWidget({
    super.key,
    this.icon,
    required this.count,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppTheme.primaryColor;
    // Tonal background: màu chủ với alpha rất thấp tạo nền nhẹ
    final bgColor = effectiveColor.withAlpha(15);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: effectiveColor.withAlpha(40)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon trong vòng tròn tonal
          if (icon != null) ...[
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: effectiveColor.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: effectiveColor, size: 16),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            count,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: effectiveColor,
              height: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: effectiveColor.withAlpha(180),
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}
