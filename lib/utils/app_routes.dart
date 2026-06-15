import 'package:flutter/material.dart';
import 'app_constants.dart';
import '../screens/placeholder_screen.dart';
import '../widgets/navigation/main_scaffold.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_step1_screen.dart';
import '../screens/auth/register_step2_screen.dart';
import '../screens/auth/register_step3_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/change_password_screen.dart';
import '../screens/courses/course_list_screen.dart';
import '../screens/courses/course_detail_screen.dart';
import '../screens/courses/topic_list_screen.dart';
import '../screens/courses/topic_detail_screen.dart';
import '../screens/courses/topic_form_screen.dart';
import '../screens/courses/registration_approval_screen.dart';
import '../screens/courses/registration_detail_screen.dart';
import '../screens/courses/topic_proposal_approval_screen.dart';
import '../models/registration_model.dart';
import '../screens/courses/lecturer_course_manage_screen.dart';
import '../screens/notifications/notification_list_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/friend_list_screen.dart';
import '../screens/profile/peer_review_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/admin/admin_user_list_screen.dart';
import '../screens/home/admin_dashboard_screen.dart';
import '../screens/admin/admin_user_detail_screen.dart';
import '../screens/admin/admin_course_form_screen.dart';
import '../screens/admin/create_lecturer_screen.dart';
import '../models/course_model.dart';
import '../models/topic_model.dart';
import '../models/user_model.dart';
import '../models/group_model.dart';
import '../models/task_model.dart';
import '../screens/groups/group_list_screen.dart';
import '../screens/groups/group_detail_screen.dart';
import '../screens/groups/create_group_screen.dart';
import '../screens/groups/join_group_screen.dart';
import '../screens/groups/group_members_screen.dart';
import '../screens/groups/group_chat_screen.dart';
import '../screens/groups/group_tasks_screen.dart';
import '../screens/groups/task_form_screen.dart';
import '../screens/groups/task_detail_screen.dart';
import '../screens/groups/group_documents_screen.dart';
import '../screens/groups/group_settings_screen.dart';

/* AppRoutes: class trung tâm quản lý toàn bộ điều hướng (routing) của app.
   Flutter hỗ trợ "named routes" — thay vì push trực tiếp widget,
   ta điều hướng bằng tên chuỗi: Navigator.pushNamed(context, '/login').
   AppRoutes.onGenerateRoute() nhận tên route và trả về màn hình tương ứng. */
/// Central route registry.
/// Replace PlaceholderScreen entries with real screens as each phase ships.
class AppRoutes {
  /* Constructor private: ngăn tạo instance — tất cả method đều static.
     Pattern tương tự AppConstants, AppTheme. */
  AppRoutes._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /* static Route<dynamic> onGenerateRoute(RouteSettings settings):
     Hàm xử lý routing tập trung. Flutter gọi hàm này mỗi khi app điều hướng.
     RouteSettings: object chứa 2 thông tin quan trọng:
       - settings.name: tên route (ví dụ '/login', '/groups/detail')
       - settings.arguments: dữ liệu truyền kèm (object bất kỳ)
     Route<dynamic>: kiểu trả về — dynamic vì mỗi route có thể trả về kiểu khác nhau. */
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    /* switch-case routing pattern: so sánh settings.name với từng hằng số route.
       Hiệu quả hơn if-else dài vì Dart tối ưu switch với String.
       Mỗi case trả về 1 Route object bằng hàm helper _build(). */
    switch (settings.name) {
      // ── Splash ────────────────────────────────────────────────────────────
      case AppConstants.routeSplash:
        return _build(const SplashScreen(), settings);

      // ── Root / home ───────────────────────────────────────────────────────
      case AppConstants.routeHome:
        return _build(const MainScaffold(), settings);

      // ── Auth ──────────────────────────────────────────────────────────────
      case AppConstants.routeLogin:
        return _build(const LoginScreen(), settings);
      // 2 route khác nhau đều dẫn đến cùng màn hình bước 1 đăng ký
      case AppConstants.routeRegister:
      case AppConstants.routeRegisterStep1:
        return _build(const RegisterStep1Screen(), settings);
      case AppConstants.routeRegisterStep2:
        // Nhận dữ liệu từ bước 1 và truyền vào màn hình bước 2
        final step2Data = settings.arguments is Map
            ? Map<String, String>.from(settings.arguments as Map)
            : <String, String>{};
        return _build(
          RegisterStep2Screen(registrationData: step2Data),
          settings,
        );
      case AppConstants.routeRegisterStep3:
        // Nhận dữ liệu từ bước 2 (đã bao gồm dữ liệu bước 1) và truyền vào bước 3
        final step3Data = settings.arguments is Map
            ? Map<String, String>.from(settings.arguments as Map)
            : <String, String>{};
        return _build(
          RegisterStep3Screen(registrationData: step3Data),
          settings,
        );
      case AppConstants.routeForgotPassword:
        return _build(const ForgotPasswordScreen(), settings);
      case AppConstants.routeChangePassword:
        final requireCurrentPassword = settings.arguments == true;
        return _build(
          ChangePasswordScreen(requireCurrentPassword: requireCurrentPassword),
          settings,
        );

      // ── Profile ───────────────────────────────────────────────────────────
      case AppConstants.routeProfile:
        return _build(const ProfileScreen(), settings);
      case AppConstants.routeEditProfile:
        return _build(const EditProfileScreen(), settings);
      case AppConstants.routeFriendList:
        final friendInitialTab = settings.arguments is int
            ? settings.arguments as int
            : 0;
        return _build(
          FriendListScreen(initialTabIndex: friendInitialTab),
          settings,
        );
      case AppConstants.routePeerReview:
        return _build(const PeerReviewScreen(), settings);
      case AppConstants.routeSettings:
        return _build(const SettingsScreen(), settings);

      // ── Courses ───────────────────────────────────────────────────────────
      case AppConstants.routeCourseList:
        return _build(const CourseListScreen(), settings);
      case AppConstants.routeCourseDetail:
        /* settings.arguments: dữ liệu được truyền khi gọi pushNamed.
           Ví dụ: Navigator.pushNamed(context, routeCourseDetail, arguments: courseObject)
           Cần ép kiểu (cast) bằng `is` để kiểm tra an toàn trước khi dùng `as`.
           Nếu không phải CourseModel, gán null → màn hình tự xử lý trường hợp null. */
        final course = settings.arguments is CourseModel
            ? settings.arguments as CourseModel
            : null;
        return _build(CourseDetailScreen(course: course), settings);

      // ── Topics ────────────────────────────────────────────────────────────
      case AppConstants.routeTopicList:
        final topicCourse = settings.arguments is CourseModel
            ? settings.arguments as CourseModel
            : null;
        return _build(TopicListScreen(course: topicCourse), settings);
      case AppConstants.routeTopicDetail:
        final topic = settings.arguments is TopicModel
            ? settings.arguments as TopicModel
            : null;
        return _build(TopicDetailScreen(topic: topic), settings);
      case '/topics/form':
        // arguments là TopicModel → chế độ chỉnh sửa
        // arguments là String (courseId) → chế độ tạo mới
        if (settings.arguments is TopicModel) {
          return _build(
            TopicFormScreen(topic: settings.arguments as TopicModel),
            settings,
          );
        }
        return _build(
          TopicFormScreen(
            courseId: settings.arguments is String
                ? settings.arguments as String
                : '',
          ),
          settings,
        );

      // ── Groups ────────────────────────────────────────────────────────────
      case AppConstants.routeGroupList:
        return _build(const GroupListScreen(), settings);
      case AppConstants.routeGroupDetail:
        final group = settings.arguments is GroupModel
            ? settings.arguments as GroupModel
            : null;
        return _build(GroupDetailScreen(group: group), settings);
      case AppConstants.routeGroupCreate:
        return _build(const CreateGroupScreen(), settings);
      case AppConstants.routeGroupJoin:
        return _build(const JoinGroupScreen(), settings);
      case AppConstants.routeGroupMembers:
        final membersGroup = settings.arguments is GroupModel
            ? settings.arguments as GroupModel
            : null;
        return _build(GroupMembersScreen(group: membersGroup), settings);
      case AppConstants.routeGroupChat:
        final chatGroup = settings.arguments is GroupModel
            ? settings.arguments as GroupModel
            : null;
        return _build(GroupChatScreen(group: chatGroup), settings);
      case AppConstants.routeGroupTasks:
        final tasksGroup = settings.arguments is GroupModel
            ? settings.arguments as GroupModel
            : null;
        return _build(GroupTasksScreen(group: tasksGroup), settings);
      case AppConstants.routeTaskForm:
        final taskGroup = settings.arguments is GroupModel
            ? settings.arguments as GroupModel
            : null;
        final groupId = settings.arguments is String
            ? settings.arguments as String
            : null;
        return _build(
          TaskFormScreen(group: taskGroup, groupId: groupId),
          settings,
        );
      case AppConstants.routeTaskDetail:
        final taskArgs = settings.arguments;
        TaskModel? task;
        GroupModel? group;
        if (taskArgs is TaskModel) {
          task = taskArgs;
        } else if (taskArgs is Map<String, dynamic>) {
          task = taskArgs['task'] as TaskModel?;
          group = taskArgs['group'] as GroupModel?;
        }
        if (task == null) {
          return _build(
            const PlaceholderScreen(
              title: 'Không tìm thấy công việc',
              icon: Icons.error_outline,
            ),
            settings,
          );
        }
        return _build(TaskDetailScreen(task: task, group: group), settings);
      case AppConstants.routeGroupDocuments:
        final docsGroup = settings.arguments is GroupModel
            ? settings.arguments as GroupModel
            : null;
        return _build(GroupDocumentsScreen(group: docsGroup), settings);
      case AppConstants.routeGroupSettings:
        final settingsGroup = settings.arguments is GroupModel
            ? settings.arguments as GroupModel
            : null;
        return _build(GroupSettingsScreen(group: settingsGroup), settings);

      // ── Registrations ─────────────────────────────────────────────────────
      case AppConstants.routeRegistrationList:
        final approvalCourse = settings.arguments is CourseModel
            ? settings.arguments as CourseModel
            : null;
        if (approvalCourse == null) {
          return _build(const LecturerCourseManageScreen(), settings);
        }
        return _build(
          RegistrationApprovalScreen(course: approvalCourse),
          settings,
        );
      case AppConstants.routeRegistrationDetail:
        final reg = settings.arguments is RegistrationModel
            ? settings.arguments as RegistrationModel
            : null;
        if (reg == null) {
          return _build(
            const PlaceholderScreen(
              title: 'Không tìm thấy đơn',
              icon: Icons.error_outline,
            ),
            settings,
          );
        }
        return _build(RegistrationDetailScreen(registration: reg), settings);
      case AppConstants.routeRegistrationCreate:
        return _build(const CourseListScreen(), settings);
      case AppConstants.routeTopicProposalApproval:
        return _build(const TopicProposalApprovalScreen(), settings);

      // ── Notifications ─────────────────────────────────────────────────────
      case AppConstants.routeNotificationList:
        return _build(const NotificationListScreen(), settings);

      // ── Lecturer ──────────────────────────────────────────────────────────
      case AppConstants.routeLecturerCourseManage:
        return _build(const LecturerCourseManageScreen(), settings);

      // ── Admin ─────────────────────────────────────────────────────────────
      case AppConstants.routeAdminDashboard:
        return _build(const AdminDashboardScreen(), settings);
      case AppConstants.routeAdminUsers:
        return _build(const AdminUserListScreen(), settings);
      case AppConstants.routeAdminUserDetail:
        final adminUser = settings.arguments is UserModel
            ? settings.arguments as UserModel
            : null;
        return _build(AdminUserDetailScreen(user: adminUser), settings);
      case AppConstants.routeAdminCourses:
      case AppConstants.routeAdminCourseForm:
        final editCourse = settings.arguments is CourseModel
            ? settings.arguments as CourseModel
            : null;
        return _build(AdminCourseFormScreen(course: editCourse), settings);
      case AppConstants.routeCreateLecturer:
        return _build(const CreateLecturerScreen(), settings);

      // ── Fallback ──────────────────────────────────────────────────────────
      /* default: xử lý route không tồn tại — tránh crash app.
         Hiển thị màn hình lỗi thay vì để app crash với exception. */
      default:
        return _build(
          const PlaceholderScreen(
            title: 'Trang khong tim thay',
            icon: Icons.error_outline,
          ),
          settings,
        );
    }
  }

  /* _build(): hàm helper private — tạo MaterialPageRoute từ widget và settings.
     MaterialPageRoute: loại Route mặc định của Material app.
     - Trên Android: slide từ phải sang trái khi push, ngược lại khi pop.
     - Trên iOS: slide từ phải, có thể vuốt ngược để back.
     builder: (_) => page: hàm build widget, `_` là BuildContext không dùng ở đây.
     settings: truyền lại RouteSettings để Flutter tracking route hiện tại. */
  static MaterialPageRoute<dynamic> _build(
    Widget page,
    RouteSettings settings,
  ) => MaterialPageRoute(builder: (_) => page, settings: settings);
}
