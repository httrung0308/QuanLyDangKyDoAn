import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/topic_proposal_provider.dart';
import '../../services/group_service.dart';
import '../../services/course_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/course_card_widget.dart';
import '../../widgets/common/stat_card_widget.dart';
import '../../widgets/common/user_avatar_widget.dart';

// LecturerDashboardScreen: trang chủ dành cho giảng viên
// Hiển thị thống kê và danh sách đăng ký chờ duyệt
class LecturerDashboardScreen extends StatefulWidget {
  const LecturerDashboardScreen({super.key});

  @override
  State<LecturerDashboardScreen> createState() =>
      _LecturerDashboardScreenState();
}

class _LecturerDashboardScreenState extends State<LecturerDashboardScreen> {
  // Map để lưu groupName theo groupId
  Map<String, String> _groupNames = {};
  // Map để lưu courseName theo courseId
  Map<String, String> _courseNames = {};
  bool _loadingNames = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final courseProvider = context.read<CourseProvider>();
    final topicProposalProvider = context.read<TopicProposalProvider>();
    final userId = context.read<UserProvider>().currentUser?.id ?? '';
    await Future.wait([
      courseProvider.load(),
      topicProposalProvider.load(userId),
    ]);
    // Load group names và course names cho pending topics
    await _loadTopicRelatedNames();
  }

  Future<void> _loadTopicRelatedNames() async {
    final topicProposalProvider = context.read<TopicProposalProvider>();
    final pending = topicProposalProvider.pending;
    if (pending.isEmpty) {
      if (mounted) {
        setState(() {
          _groupNames = {};
          _courseNames = {};
          _loadingNames = false;
        });
      }
      return;
    }

    setState(() => _loadingNames = true);

    final groupNames = <String, String>{};
    final courseNames = <String, String>{};

    for (final topic in pending) {
      // Lấy group name
      if (topic.proposingGroupId.isNotEmpty &&
          topic.proposingGroupName.isEmpty &&
          !groupNames.containsKey(topic.proposingGroupId)) {
        final group = await GroupService.instance.getGroupById(
          topic.proposingGroupId,
        );
        if (group != null) {
          groupNames[topic.proposingGroupId] = group.name;
        }
      }
      // Lấy course name
      if (topic.courseId.isNotEmpty &&
          !courseNames.containsKey(topic.courseId)) {
        final course = await CourseService.instance.getCourse(topic.courseId);
        if (course != null) {
          courseNames[topic.courseId] = course.name;
        }
      }
    }

    if (mounted) {
      setState(() {
        _groupNames = groupNames;
        _courseNames = courseNames;
        _loadingNames = false;
      });
    }
  }

  Future<void> _onRefresh() async {
    final courseProvider = context.read<CourseProvider>();
    final topicProposalProvider = context.read<TopicProposalProvider>();
    final userId = context.read<UserProvider>().currentUser?.id ?? '';
    await Future.wait([
      courseProvider.load(),
      topicProposalProvider.reload(userId),
    ]);
    await _loadTopicRelatedNames();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _buildGreetingCard(),
            _buildStatsRow(),
            _buildSectionHeader('Đề tài chờ duyệt', context),
            _buildPendingList(context),
            _buildSectionHeader2('Môn học giảng dạy'),
            _buildCoursesList(context),
          ],
        ),
      ),
    );
  }

  // _buildAppBar: thanh tiêu đề với icon thông báo có badge
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final unreadCount = context.watch<NotificationProvider>().unreadCount;
    return AppBar(
      title: const Text('Trang chủ'),
      actions: [
        // Stack: chồng badge lên icon
        Stack(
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
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    unreadCount > 99 ? '99+' : '$unreadCount',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // _buildGreetingCard: thẻ chào với gradient màu xanh lá (màu dành cho giảng viên)
  Widget _buildGreetingCard() {
    final user = context.watch<UserProvider>().currentUser;
    final name = user?.displayName ?? '';
    return Container(
      margin: const EdgeInsets.all(AppConstants.paddingStandard),
      padding: const EdgeInsets.all(AppConstants.paddingStandard),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), AppTheme.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin chào,',
                  style: TextStyle(
                    color: Colors.white.withAlpha(200),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name.isEmpty ? 'Giảng viên' : name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Giảng viên',
                  style: TextStyle(
                    color: Colors.white.withAlpha(180),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          UserAvatarWidget(
            avatarUrl: user?.avatarUrl,
            displayName: name.isEmpty ? 'Giảng viên' : name,
            size: 56,
            backgroundColor: Colors.white.withAlpha(50),
          ),
        ],
      ),
    );
  }

  // _buildStatsRow: 3 thẻ thống kê: Môn quản lý, Đề tài, Chờ duyệt
  Widget _buildStatsRow() {
    final userProvider = context.watch<UserProvider>();
    final courseProvider = context.watch<CourseProvider>();
    final topicProposalProvider = context.watch<TopicProposalProvider>();
    final currentUserId = userProvider.currentUser?.id ?? '';

    // Filter courses chỉ hiện môn giảng viên này phụ trách
    final myCourses = courseProvider.courses
        .where((c) => c.lecturerIds.contains(currentUserId))
        .toList();

    final pendingCount = topicProposalProvider.pending.length;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingStandard,
      ),
      child: Row(
        children: [
          Expanded(
            child: StatCardWidget(
              icon: Icons.school_outlined,
              count: '${myCourses.length}',
              label: 'Môn quản lý',
              color: AppTheme.primaryColor,
            ),
          ),
          Expanded(
            child: StatCardWidget(
              icon: Icons.topic_outlined,
              count: '—',
              label: 'Đề tài',
              color: AppTheme.secondaryColor,
            ),
          ),
          Expanded(
            child: StatCardWidget(
              icon: Icons.pending_outlined,
              count: '$pendingCount',
              label: 'Chờ duyệt',
              color: AppTheme.tertiaryColor,
            ),
          ),
        ],
      ),
    );
  }

  // _buildSectionHeader: tiêu đề section có nút "Xem tất cả" đến màn duyệt đăng ký
  Widget _buildSectionHeader(String title, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          // Spacer: đẩy nút "Xem tất cả" sang bên phải
          const Spacer(),
          TextButton(
            onPressed: () => Navigator.pushNamed(
              context,
              AppConstants.routeTopicProposalApproval,
            ),
            child: const Text('Xem tất cả'),
          ),
        ],
      ),
    );
  }

  // _buildSectionHeader2: tiêu đề section đơn giản không có nút "Xem tất cả"
  Widget _buildSectionHeader2(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }

  // _buildPendingList: danh sách đề tài đề xuất đang chờ giảng viên duyệt
  Widget _buildPendingList(BuildContext context) {
    final topicProposalProvider = context.watch<TopicProposalProvider>();
    final pending = topicProposalProvider.pending;
    if (topicProposalProvider.isLoading || _loadingNames) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (pending.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Không có đề tài nào chờ duyệt.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return Column(
      children: pending.take(5).map((topic) {
        final groupName = topic.proposingGroupName.isNotEmpty
            ? topic.proposingGroupName
            : (_groupNames[topic.proposingGroupId] ?? 'Nhóm không tên');
        final courseName = _courseNames[topic.courseId] ?? '';
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFFF3E0),
              child: Icon(Icons.pending, color: Color(0xFFE65100)),
            ),
            title: Text(
              topic.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              courseName.isNotEmpty ? '$groupName • $courseName' : groupName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Text(
              'Xem',
              style: TextStyle(color: AppTheme.primaryColor),
            ),
            onTap: () => Navigator.pushNamed(
              context,
              AppConstants.routeTopicProposalApproval,
            ),
          ),
        );
      }).toList(),
    );
  }

  // _buildCoursesList: danh sách môn học dạng card dọc (chỉ môn giảng viên phụ trách)
  Widget _buildCoursesList(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final courseProvider = context.watch<CourseProvider>();
    final currentUserId = userProvider.currentUser?.id ?? '';

    // Filter: chỉ hiện môn học mà giảng viên này phụ trách
    final courses = courseProvider.courses
        .where((c) => c.lecturerIds.contains(currentUserId))
        .toList();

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
          'Không có môn học nào.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return Column(
      children: courses.map((course) {
        return CourseCardWidget(
          course: course,
          onTap: () => Navigator.pushNamed(
            context,
            AppConstants.routeCourseDetail,
            arguments: course,
          ),
        );
      }).toList(),
    );
  }
}
