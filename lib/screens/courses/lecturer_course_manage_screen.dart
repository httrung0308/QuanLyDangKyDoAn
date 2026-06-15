import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course_model.dart';
import '../../providers/course_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/course_service.dart';
import '../../services/excel_enrollment_service.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_state_widget.dart';
import '../../widgets/common/status_badge_widget.dart';

/* LecturerCourseManageScreen: màn hình giảng viên quản lý môn học của mình.
   Hiển thị danh sách môn học từ REST, cho phép upload danh sách MSSV
   (file .xlsx) để cập nhật sinh viên được học từng môn. */
class LecturerCourseManageScreen extends StatefulWidget {
  const LecturerCourseManageScreen({super.key});

  @override
  State<LecturerCourseManageScreen> createState() =>
      _LecturerCourseManageScreenState();
}

class _LecturerCourseManageScreenState
    extends State<LecturerCourseManageScreen> {
  // courseId → đang upload (dùng để hiện loading indicator riêng cho từng card)
  final Set<String> _uploadingCourseIds = {};

  @override
  void initState() {
    super.initState();
    // Tải tất cả môn học (giảng viên xem tất, filter phía client theo lecturerId)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().load();
    });
  }

  /* _uploadStudentList: giảng viên chọn file xlsx → parse MSSV → cập nhật REST.
     Dùng Set _uploadingCourseIds để lock nút trong lúc upload tránh double-tap. */
  Future<void> _uploadStudentList(CourseModel course) async {
    if (_uploadingCourseIds.contains(course.id)) return;
    setState(() => _uploadingCourseIds.add(course.id));

    try {
      final mssvList = await ExcelEnrollmentService.instance
          .pickAndParseMssvList();

      // null → người dùng huỷ chọn file, không làm gì
      if (mssvList == null) return;

      await CourseService.instance.updateEnrolledMssv(course.id, mssvList);

      // Reload để cập nhật số sinh viên đã enroll trên card
      if (mounted) {
        context.read<CourseProvider>().load();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã cập nhật ${mssvList.length} sinh viên cho môn ${course.name}',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingCourseIds.remove(course.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final courseProvider = context.watch<CourseProvider>();
    final currentUserId = userProvider.currentUser?.id ?? '';

    // Guard: user chưa load xong (auth race khi khởi động)
    if (userProvider.currentUser == null) return const LoadingWidget();
    if (courseProvider.isLoading) return const LoadingWidget();
    if (courseProvider.error != null) {
      return ErrorStateWidget(message: courseProvider.error!);
    }

    // Lọc phía client: chỉ hiện môn học mà giảng viên này phụ trách
    final courses = courseProvider.courses
        .where((c) => c.lecturerIds.contains(currentUserId))
        .toList();

    if (courses.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Môn học của tôi')),
        body: const Center(child: Text('Chưa có môn học nào được giao.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Môn học của tôi')),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: courses.length,
        itemBuilder: (context, index) {
          final course = courses[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(course.name, course.code, course.status),
                  const SizedBox(height: 8),
                  _buildEnrollmentStat(course.enrolledMssv.length),
                  const Divider(height: 16),
                  _CourseActions(
                    course: course,
                    isUploading: _uploadingCourseIds.contains(course.id),
                    onUpload: () => _uploadStudentList(course),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(String name, String code, String status) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                code,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ],
          ),
        ),
        StatusBadgeWidget(status: status),
      ],
    );
  }

  // Hiển thị số lượng sinh viên đã được đăng ký bằng MSSV
  Widget _buildEnrollmentStat(int count) {
    final color = count > 0 ? Colors.blue : Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_outline, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            count > 0 ? '$count sinh viên' : 'Chưa có danh sách sinh viên',
            style: TextStyle(fontSize: 11, color: color),
          ),
        ],
      ),
    );
  }
}

/* _CourseActions: widget chứa các nút hành động cho mỗi card môn học.
   Tách ra riêng để giữ LecturerCourseManageScreen dưới 200 dòng. */
class _CourseActions extends StatelessWidget {
  const _CourseActions({
    required this.course,
    required this.isUploading,
    required this.onUpload,
  });

  final CourseModel course;
  final bool isUploading;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _actionButton(
            context,
            icon: Icons.visibility_outlined,
            label: 'Chi tiết',
            onTap: () => Navigator.pushNamed(
              context,
              AppConstants.routeCourseDetail,
              arguments: course,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _actionButton(
            context,
            icon: Icons.topic_outlined,
            label: 'Đề tài',
            onTap: () => Navigator.pushNamed(
              context,
              AppConstants.routeTopicList,
              arguments: course,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _actionButton(
            context,
            icon: Icons.assignment_outlined,
            label: 'Duyệt',
            onTap: () => Navigator.pushNamed(
              context,
              AppConstants.routeRegistrationList,
              arguments: course,
            ),
          ),
        ),
        const SizedBox(width: 6),
        // Nút upload danh sách sinh viên — hiện spinner khi đang xử lý
        Expanded(
          child: isUploading
              ? const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : _actionButton(
                  context,
                  icon: Icons.upload_file_outlined,
                  label: 'DS SV',
                  color: Colors.teal,
                  onTap: onUpload,
                ),
        ),
      ],
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 14, color: effectiveColor),
      label: Text(
        label,
        style: TextStyle(fontSize: 10, color: effectiveColor),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        side: BorderSide(color: effectiveColor.withAlpha(100)),
      ),
    );
  }
}
