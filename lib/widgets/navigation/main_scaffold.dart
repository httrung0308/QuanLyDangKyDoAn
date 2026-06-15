import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/notification_provider.dart';
import '../../screens/home/student_dashboard_screen.dart';
import '../../screens/home/lecturer_dashboard_screen.dart';
import '../../screens/courses/course_list_screen.dart';
import '../../screens/courses/lecturer_course_manage_screen.dart';
import '../../screens/courses/topic_proposal_approval_screen.dart';
import '../../screens/groups/group_list_screen.dart';
import '../../screens/notifications/notification_list_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../services/messaging_service.dart';
import '../../utils/app_constants.dart';

/* MainScaffold: khung điều hướng chính của app sau khi đăng nhập.
   Tự động render tabs phù hợp theo role: student (5 tab) hoặc lecturer (4 tab).
   Admin không dùng MainScaffold — được redirect thẳng đến AdminDashboardScreen. */
class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;
  String? _loadedUnreadForUserId;
  StreamSubscription? _foregroundNotificationSub;

  // ── Cấu hình tabs cho sinh viên ─────────────────────────────────────────
  static const _studentScreens = <Widget>[
    StudentDashboardScreen(),
    CourseListScreen(),
    GroupListScreen(),
    NotificationListScreen(),
    ProfileScreen(),
  ];

  static const _studentTabs = <_TabItem>[
    _TabItem(
      label: 'Trang chủ',
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
    ),
    _TabItem(
      label: 'Môn học',
      icon: Icons.school_outlined,
      activeIcon: Icons.school,
    ),
    _TabItem(
      label: 'Nhóm',
      icon: Icons.group_outlined,
      activeIcon: Icons.group,
    ),
    _TabItem(
      label: 'Thông báo',
      icon: Icons.notifications_outlined,
      activeIcon: Icons.notifications,
    ),
    _TabItem(
      label: 'Cá nhân',
      icon: Icons.person_outlined,
      activeIcon: Icons.person,
    ),
  ];

  // ── Cấu hình tabs cho giảng viên ────────────────────────────────────────
  static const _lecturerScreens = <Widget>[
    LecturerDashboardScreen(),
    LecturerCourseManageScreen(),
    TopicProposalApprovalScreen(),
    ProfileScreen(),
  ];

  static const _lecturerTabs = <_TabItem>[
    _TabItem(
      label: 'Trang chủ',
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
    ),
    _TabItem(
      label: 'Môn học',
      icon: Icons.school_outlined,
      activeIcon: Icons.school,
    ),
    _TabItem(
      label: 'Duyệt ĐT',
      icon: Icons.assignment_outlined,
      activeIcon: Icons.assignment,
    ),
    _TabItem(
      label: 'Cá nhân',
      icon: Icons.person_outlined,
      activeIcon: Icons.person,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _foregroundNotificationSub = MessagingService.instance.onMessage.listen((
      _,
    ) {
      if (!mounted) return;
      final user = context.read<UserProvider>().currentUser;
      if (user == null) return;
      context.read<NotificationProvider>().sync(user.id);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.watch<UserProvider>().currentUser;
    if (user == null || user.id == _loadedUnreadForUserId) return;
    _loadedUnreadForUserId = user.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<NotificationProvider>().loadUnreadCount(user.id);
    });
  }

  @override
  void dispose() {
    _foregroundNotificationSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.currentUser;

    // Nếu đang loading → chờ để tránh flash nội dung sai trước khi role được xác định.
    if (userProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed(AppConstants.routeLogin);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Defensive redirect: nếu admin lạc vào MainScaffold → chuyển thẳng sang admin dashboard
    if (user.isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/admin/dashboard');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isLecturer = user.isLecturer;
    final unreadCount = context.watch<NotificationProvider>().unreadCount;

    final screens = isLecturer ? _lecturerScreens : _studentScreens;
    final tabs = isLecturer ? _lecturerTabs : _studentTabs;

    // Reset index khi số tab thay đổi (tránh IndexError)
    final safeIndex = _currentIndex.clamp(0, screens.length - 1);

    return Scaffold(
      // IndexedStack: giữ nguyên trạng thái của từng tab khi chuyển qua lại
      body: IndexedStack(index: safeIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: safeIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: List.generate(tabs.length, (i) {
          final tab = tabs[i];
          final isNotificationTab = !isLecturer && i == 3;
          IconData icon = tab.icon;
          if (isNotificationTab && unreadCount > 0) {
            return BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon),
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        unreadCount > 99 ? '99+' : '$unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              activeIcon: Icon(tab.activeIcon),
              label: tab.label,
            );
          }
          return BottomNavigationBarItem(
            icon: Icon(icon),
            activeIcon: Icon(tab.activeIcon),
            label: tab.label,
          );
        }),
      ),
    );
  }
}

// _TabItem: cấu hình một tab điều hướng (private, chỉ dùng trong file này)
class _TabItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _TabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
