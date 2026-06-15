import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../providers/course_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_theme.dart';
import 'status_badge_widget.dart';

/// GroupCardWidget — card nhóm với tên môn học từ CourseProvider, badge vai trò.
class GroupCardWidget extends StatelessWidget {
  final GroupModel group;
  final VoidCallback? onTap;

  const GroupCardWidget({super.key, required this.group, this.onTap});

  @override
  Widget build(BuildContext context) {
    // Lấy tên môn học từ CourseProvider (dữ liệu thật từ Firestore)
    final course = context.watch<CourseProvider>().getCourse(group.courseId);
    // Kiểm tra user hiện tại có phải trưởng nhóm không
    final currentUserId = context.read<UserProvider>().currentUser?.id;
    final isLeader = group.leaderId == currentUserId;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: tên nhóm + badge trạng thái
              Row(
                children: [
                  Expanded(
                    child: Text(
                      group.name,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  StatusBadgeWidget(status: group.status),
                ],
              ),
              // Tên môn học (hoặc "Đang tải..." nếu chưa có trong cache)
              const SizedBox(height: 4),
              Text(
                course?.name ?? 'Môn học không xác định',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: course != null ? AppTheme.textSecondary : Colors.grey[400],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 14),
              // Footer: icon thành viên + số lượng + badge trưởng nhóm
              Row(
                children: [
                  Icon(Icons.group_outlined, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    '${group.memberCount} thành viên',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  if (isLeader) _buildLeaderBadge(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFD54F)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 12, color: Color(0xFFF57F17)),
          const SizedBox(width: 3),
          Text(
            'Trưởng nhóm',
            style: GoogleFonts.inter(
              fontSize: 11,
              color: const Color(0xFFF57F17),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
