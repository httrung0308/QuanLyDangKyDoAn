import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/course_model.dart';
import '../../providers/user_provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/notification_provider.dart';
import '../../services/user_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/course_card_widget.dart';
import '../../widgets/common/stat_card_widget.dart';
import '../../widgets/common/user_avatar_widget.dart';

/// StudentDashboardScreen — trang chủ sinh viên với greeting card, stats, courses.
class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  // _lecturerNames: map từ lecturerId → displayName, fetch từ Firestore một lần
  Map<String, String> _lecturerNames = {};
  bool _loadingLecturers = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = context.read<UserProvider>();
    final courseProvider = context.read<CourseProvider>();
    final groupProvider = context.read<GroupProvider>();
    final currentUser = user.currentUser;
    final mssv = currentUser?.isStudent == true ? currentUser?.mssv : null;
    await Future.wait([
      courseProvider.load(mssv: mssv),
      if (currentUser != null) groupProvider.loadMyGroups(currentUser.id),
    ]);
    _loadLecturerNames(courseProvider.courses);
  }

  Future<void> _loadLecturerNames(List<CourseModel> courses) async {
    if (_loadingLecturers) return;
    _loadingLecturers = true;
    // Collect all unique lecturerIds from all courses
    final allIds = <String>{};
    for (final course in courses) {
      allIds.addAll(course.lecturerIds);
    }
    if (allIds.isEmpty) {
      if (mounted) {
        setState(() => _lecturerNames = {});
      }
      _loadingLecturers = false;
      return;
    }
    final names = await UserService.instance.getUserNamesByIds(allIds.toList());
    if (mounted) {
      setState(() => _lecturerNames = names);
      _loadingLecturers = false;
    }
  }

  String _getLecturerDisplayName(List<String> lecturerIds) {
    if (lecturerIds.isEmpty) return 'Chưa có giảng viên';
    // Lấy tên đầu tiên trong danh sách lecturerIds
    return _lecturerNames[lecturerIds.first] ?? 'Giảng viên';
  }

  Future<void> _onRefresh() async {
    final user = context.read<UserProvider>();
    final courseProvider = context.read<CourseProvider>();
    final groupProvider = context.read<GroupProvider>();
    final currentUser = user.currentUser;
    final mssv = currentUser?.isStudent == true ? currentUser?.mssv : null;
    await Future.wait([
      courseProvider.load(mssv: mssv),
      if (currentUser != null) groupProvider.reload(currentUser.id),
    ]);
    _loadLecturerNames(courseProvider.courses);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            _buildGreetingCard(context),
            _buildStatsRow(context),
            _buildSectionHeader(
              'Môn học của tôi',
              onSeeAll: () =>
                  Navigator.pushNamed(context, AppConstants.routeCourseList),
            ),
            _buildCoursesList(context),
            _buildSectionHeader('Nhóm của tôi'),
            _buildGroupCard(context),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final unreadCount = context.watch<NotificationProvider>().unreadCount;
    return AppBar(
      title: Text(
        'Trang chủ',
        style: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppConstants.routeNotificationList,
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE53935),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        unreadCount > 99 ? '99+' : '$unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGreetingCard(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final name = user?.displayName ?? '';
    final className = user?.isStudent == true ? (user?.className ?? '') : '';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryDark,
            AppTheme.primaryColor,
            Color(0xFF1976D2),
          ],
          stops: [0.0, 0.6, 1.0],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withAlpha(60),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin chào,',
                  style: GoogleFonts.inter(
                    color: Colors.white.withAlpha(190),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  name.isEmpty ? 'Sinh viên' : name,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                if (className.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      className,
                      style: GoogleFonts.inter(
                        color: Colors.white.withAlpha(200),
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withAlpha(80), width: 2),
            ),
            child: UserAvatarWidget(
              avatarUrl: user?.avatarUrl,
              displayName: name.isEmpty ? 'Sinh viên' : name,
              size: 52,
              backgroundColor: Colors.white.withAlpha(35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    final courseProvider = context.watch<CourseProvider>();
    final groupProvider = context.watch<GroupProvider>();
    final courses = courseProvider.courses;
    final myGroups = groupProvider.myGroups;
    final registeredTopicCount = myGroups
        .where((group) => group.isRegistered)
        .length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: StatCardWidget(
              icon: Icons.school_outlined,
              count: '${courses.length}',
              label: 'Môn học',
            ),
          ),
          Expanded(
            child: StatCardWidget(
              icon: Icons.group_outlined,
              count: '${myGroups.length}',
              label: 'Nhóm',
              color: AppTheme.secondaryColor,
            ),
          ),
          Expanded(
            child: StatCardWidget(
              icon: Icons.topic_outlined,
              count: '$registeredTopicCount',
              label: 'Đề tài',
              color: AppTheme.tertiaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 12, 8),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const Spacer(),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('Xem tất cả', style: GoogleFonts.inter(fontSize: 13)),
            ),
        ],
      ),
    );
  }

  Widget _buildCoursesList(BuildContext context) {
    final courseProvider = context.watch<CourseProvider>();
    final courses = courseProvider.courses;

    if (courseProvider.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (courses.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Chưa có môn học nào.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: courses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 0),
        itemBuilder: (context, index) {
          final course = courses[index];
          return SizedBox(
            width: 260,
            child: CourseCardWidget(
              course: course,
              lecturerName: _getLecturerDisplayName(course.lecturerIds),
              onTap: () => Navigator.pushNamed(
                context,
                AppConstants.routeCourseDetail,
                arguments: course,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGroupCard(BuildContext context) {
    final groupProvider = context.watch<GroupProvider>();
    final myGroups = groupProvider.myGroups;
    if (groupProvider.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      );
    }
    if (myGroups.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Bạn chưa tham gia nhóm nào.',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ),
      );
    }
    final group = myGroups.first;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: InkWell(
          onTap: () => Navigator.pushNamed(
            context,
            AppConstants.routeGroupDetail,
            arguments: group,
          ),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.group_rounded,
                    color: AppTheme.secondaryColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${group.memberIds.length} thành viên',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppTheme.textMuted,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
