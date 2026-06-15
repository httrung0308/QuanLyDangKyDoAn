/* AppConstants: class tập trung tất cả hằng số dùng chung trong toàn app.
   Mục đích: tránh "magic numbers/strings" — tức là tránh viết cứng
   số 16.0 hay chuỗi '/login' trực tiếp trong code.
   Khi cần thay đổi, chỉ sửa 1 chỗ tại đây, toàn app tự cập nhật. */
/// Central place for app-wide constant values.
/// Import this file wherever literal magic numbers are needed.
class AppConstants {
  /* Constructor private AppConstants._(): ngăn không cho tạo instance.
     Đây là "utility class pattern" — class chỉ chứa static const,
     không bao giờ cần tạo object `var c = AppConstants();`.
     Dấu _ đặt trước tên constructor → constructor private trong Dart. */
  AppConstants._();

  // ── App info ─────────────────────────────────────────────────────────────
  /* static const String: hằng chuỗi tĩnh.
     static → thuộc về class, dùng qua AppConstants.appName (không cần tạo object).
     const → giá trị bất biến tại compile time, hiệu quả hơn final ở runtime. */
  static const String appName = 'ĐK Nhóm & Đồ Án';

  // ── Spacing / padding ────────────────────────────────────────────────────
  /* Các hằng số khoảng cách (padding/margin) — dùng thống nhất toàn app.
     double: kiểu số thực, vì Flutter dùng logic pixels (không phải pixel thật).
     Quy ước: Small < Medium < Standard < Large < XLarge. */
  static const double paddingSmall = 4.0;
  static const double paddingMedium = 8.0;
  static const double paddingStandard = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;

  // ── Border radius ────────────────────────────────────────────────────────
  /* Độ bo tròn góc — dùng khi tạo RoundedRectangleBorder hoặc BorderRadius.
     Giữ nhất quán giúp app có diện mạo đồng bộ. */
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 24.0;

  // ── Icon sizes ───────────────────────────────────────────────────────────
  /* Kích thước icon — dùng khi truyền `size:` cho Icon widget.
     iconSizeLarge và XLarge dùng cho empty state hoặc avatar lớn. */
  static const double iconSizeSmall = 18.0;
  static const double iconSizeDefault = 24.0;
  static const double iconSizeLarge = 48.0;
  static const double iconSizeXLarge = 64.0;

  // ── Group size constraints ───────────────────────────────────────────────
  /* Giới hạn kích thước nhóm — dùng trong validation form tạo nhóm.
     int: kiểu số nguyên vì số người không có phần lẻ. */
  static const int maxGroupSize = 5;
  static const int minGroupSize = 3;

  static const List<String> facultyOptions = [
    'Khoa Công nghệ Điện - Điện tử',
    'Khoa Tài chính Kế toán',
    'Khoa Công nghệ Cơ khí',
    'Khoa Du lịch và Ẩm thực',
    'Khoa Quản trị Kinh doanh',
    'Khoa Giáo dục thể chất và Quốc phòng An ninh',
    'Khoa Ngoại ngữ',
    'Khoa Công nghệ May và Thời trang',
    'Khoa Công nghệ Hoá học',
    'Khoa Khoa học ứng dụng',
    'Khoa Công nghệ Thông tin',
    'Khoa Sinh học và Môi trường',
    'Khoa Công nghệ Thực phẩm',
    'Khoa Luật',
    'Khoa Lý luận Chính trị',
    'Khoa Thương Mại',
    'Khoa Kinh tế và Quản lý Công nghiệp',
  ];

  // ── Named route paths ────────────────────────────────────────────────────
  /* Named routes: chuỗi định danh cho mỗi màn hình.
     Flutter dùng chuỗi này để điều hướng: Navigator.pushNamed(context, routeLogin).
     Quy ước: bắt đầu bằng '/', phân cấp bằng '/' (giống đường dẫn URL web).
     Tập trung tại đây để tránh typo khi dùng ở nhiều chỗ. */
  static const String routeSplash = '/';
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeRegisterStep1 = '/register/step1';
  static const String routeRegisterStep2 = '/register/step2';
  static const String routeRegisterStep3 = '/register/step3';
  static const String routeForgotPassword = '/forgot-password';
  static const String routeChangePassword = '/change-password';
  static const String routeHome = '/home';
  static const String routeProfile = '/profile';
  static const String routeEditProfile = '/profile/edit';
  static const String routeFriendList = '/profile/friends';
  static const String routePeerReview = '/profile/peer-review';
  static const String routeSettings = '/profile/settings';

  // Course routes
  static const String routeCourseList = '/courses';
  static const String routeCourseDetail = '/courses/detail';

  // Topic routes
  static const String routeTopicList = '/topics';
  static const String routeTopicDetail = '/topics/detail';

  // Group routes
  static const String routeGroupList = '/groups';
  static const String routeGroupDetail = '/groups/detail';
  static const String routeGroupCreate = '/groups/create';
  static const String routeGroupJoin = '/groups/join';
  static const String routeGroupMembers = '/groups/members';
  static const String routeGroupChat = '/groups/chat';
  static const String routeGroupTasks = '/groups/tasks';
  static const String routeGroupDocuments = '/groups/documents';
  static const String routeGroupSettings = '/groups/settings';
  static const String routeTaskForm = '/groups/task-form';
  static const String routeTaskDetail = '/groups/task-detail';

  // Registration routes
  static const String routeRegistrationList = '/registrations';
  static const String routeRegistrationDetail = '/registrations/detail';
  static const String routeRegistrationCreate = '/registrations/create';
  static const String routeTopicProposalApproval = '/topic-proposals';

  // Notification routes
  static const String routeNotificationList = '/notifications';
  static const String notificationTypeFriendRequestReceived =
      'FRIEND_REQUEST_RECEIVED';
  static const String notificationPayloadFriendRequests =
      'friend_requests_received';

  // Lecturer course management
  static const String routeLecturerCourseManage = '/lecturer/courses';
  static const String routeTopicForm = '/topics/form';

  // Admin routes
  static const String routeAdminDashboard = '/admin/dashboard';
  static const String routeAdminUsers = '/admin/users';
  static const String routeAdminUserDetail = '/admin/users/detail';
  static const String routeAdminCourses = '/admin/courses';
  static const String routeAdminCourseForm = '/admin/courses/form';
  static const String routeCreateLecturer = '/admin/create-lecturer';

  // ── SQLite / Offline Cache ─────────────────────────────────────────────────
  static const String dbName = 'doan_cache.db';
  static const int dbVersion = 1;
  static const int cacheTtlSeconds = 3600; // 1 hour
}
