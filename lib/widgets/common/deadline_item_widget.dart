import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// DeadlineItemWidget — hàng deadline với hộp ngày bên trái, màu theo mức khẩn cấp.
/// [daysLeft] < 0 = quá hạn (đỏ), 0–3 = sắp hết (cam), >3 = còn thời gian (xanh).
class DeadlineItemWidget extends StatelessWidget {
  final String title;
  final String courseName;
  final String dateLabel;
  final int daysLeft;

  const DeadlineItemWidget({
    super.key,
    required this.title,
    required this.courseName,
    required this.dateLabel,
    required this.daysLeft,
  });

  Color get _urgencyColor {
    if (daysLeft < 0) return const Color(0xFFD32F2F);
    if (daysLeft <= 3) return const Color(0xFFF57C00);
    return const Color(0xFF0F9D58);
  }

  @override
  Widget build(BuildContext context) {
    final color = _urgencyColor;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDateBox(color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: const Color(0xFF0F1729),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                courseName,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: const Color(0xFF8999AB),
                ),
              ),
              const SizedBox(height: 5),
              _buildDaysChip(color),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateBox(Color color) {
    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(70)),
      ),
      child: Text(
        dateLabel,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildDaysChip(Color color) {
    final label = daysLeft < 0
        ? 'Quá hạn ${-daysLeft} ngày'
        : daysLeft == 0
            ? 'Hôm nay!'
            : 'Còn $daysLeft ngày';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}
