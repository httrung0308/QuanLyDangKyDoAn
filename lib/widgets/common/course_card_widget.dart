import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/course_model.dart';
import '../../utils/app_theme.dart';
import 'status_badge_widget.dart';

/// CourseCardWidget — card môn học với thanh màu bên trái + layout rõ ràng.
class CourseCardWidget extends StatelessWidget {
  final CourseModel course;
  final String lecturerName;
  final VoidCallback? onTap;

  const CourseCardWidget({
    super.key,
    required this.course,
    this.lecturerName = '',
    this.onTap,
  });

  // Màu accent bar dựa trên status của môn học
  Color get _accentColor {
    switch (course.status.toLowerCase()) {
      case 'open':
        return AppTheme.secondaryColor;
      case 'closed':
        return AppTheme.textMuted;
      default:
        return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Thanh màu accent dọc bên trái (4px)
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: _accentColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
              // Nội dung card
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBadgeRow(),
                      const SizedBox(height: 8),
                      Text(
                        course.name,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.textPrimary,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      _buildMeta(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadgeRow() {
    return Row(
      children: [
        // Badge mã môn học
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            course.code,
            style: GoogleFonts.inter(
              color: AppTheme.primaryColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 6),
        // Badge học kỳ
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: AppTheme.surfaceVariant,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            course.semester,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        const Spacer(),
        StatusBadgeWidget(status: course.status),
      ],
    );
  }

  Widget _buildMeta() {
    return Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.person_outline_rounded,
              size: 13,
              color: AppTheme.textMuted,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                lecturerName.isEmpty ? 'Giảng viên' : lecturerName,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.group_outlined, size: 13, color: AppTheme.textMuted),
            const SizedBox(width: 4),
            Text(
              course.groupSizeLabel,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
