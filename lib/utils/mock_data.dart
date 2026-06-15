import '../models/user_model.dart';
import '../models/course_model.dart';
import '../models/topic_model.dart';
import '../models/group_model.dart';
import '../models/group_member_model.dart';
import '../models/message_model.dart';
import '../models/task_model.dart';
import '../models/registration_model.dart';
import '../models/notification_model.dart';
import '../models/friendship_model.dart';
import '../models/peer_review_model.dart';

/* MockData: class cung cấp dữ liệu giả (mock data) để phát triển và test UI.
   Thay thế cho database thật trong giai đoạn đầu phát triển.
   Khi backend sẵn sàng, các component UI chỉ cần đổi nguồn dữ liệu,
   không cần sửa logic hiển thị (separation of concerns). */
class MockData {
  /* Constructor private: ngăn tạo instance — tất cả member đều static.
     MockData._() → không ai có thể gọi `var d = MockData();`
     Đây là "utility class pattern" — class chỉ là container cho static data. */
  MockData._();

  /* static final: khác với static const.
     static final: giá trị tính tại runtime (lần đầu truy cập) và được cache lại.
     static const: giá trị cố định tại compile time (chỉ dùng được với literal).
     Ở đây dùng final vì UserModel.student() là constructor call — không phải literal.

     Lý do dùng static thay vì tạo object mới mỗi lần:
     - Tiết kiệm memory: chỉ tạo 1 lần, mọi nơi dùng chung cùng instance.
     - Nhất quán: mọi màn hình dùng cùng object studentA, không sợ dữ liệu khác nhau.
     - Hiệu năng: không phải khởi tạo lại mỗi lần gọi. */
  static final UserModel studentA = UserModel.student(
    id: 'u001',
    email: 'nguyenvana@huit.edu.vn',
    displayName: 'Nguyễn Văn A',
    phone: '0901234567',
    mssv: '2001230888',
    dateOfBirth: '2005-05-15',
    faculty: 'Công nghệ Thông tin',
    className: '14DHTH12',
    academicYear: '2023-2027',
  );

  static final UserModel studentB = UserModel.student(
    id: 'u002',
    email: 'tranthib@huit.edu.vn',
    displayName: 'Trần Thị B',
    phone: '0912345678',
    mssv: '2001234953',
    dateOfBirth: '2005-08-22',
    faculty: 'Công nghệ Thông tin',
    className: '14DHTH01',
    academicYear: '2023-2027',
  );

  static final UserModel studentC = UserModel.student(
    id: 'u003',
    email: 'lehoancc@huit.edu.vn',
    displayName: 'Lê Hoàng C',
    phone: '0923456789',
    mssv: '2001233636',
    dateOfBirth: '2005-12-01',
    faculty: 'Công nghệ Thông tin',
    className: '14DHBM05',
    academicYear: '2023-2027',
    // isActive: false → tài khoản bị khoá, dùng để test UI hiển thị trạng thái inactive
    isActive: false,
  );

  static final UserModel lecturerNam = UserModel.lecturer(
    id: 'u004',
    email: 'vanvuive@huit.edu.vn',
    displayName: 'TS. Nguyen Thi Ba Sau',
    phone: '0934567890',
    avatarUrl: '',
  );

  static final UserModel adminUser = UserModel.admin(
    id: 'u005',
    email: 'admin@huit.edu.vn',
    displayName: 'Quản trị viên',
    phone: '0800000001',
  );

  /* static List<UserModel> get users: getter trả về List tổng hợp tất cả users.
     Cú pháp `get tenGetter`: định nghĩa getter không tham số.
     Mỗi lần gọi MockData.users sẽ tạo List mới — nhưng các object bên trong
     (studentA, studentB, ...) vẫn là cùng instance (static final). */
  static List<UserModel> get users => [
    studentA,
    studentB,
    studentC,
    lecturerNam,
    adminUser,
  ];

  /* .where(): method của Iterable — lọc các phần tử thoả điều kiện.
     Nhận vào hàm lambda (u) => u.isStudent — trả về true/false cho mỗi phần tử.
     .toList(): chuyển kết quả Iterable thành List (cần thiết vì where() trả về lazy Iterable). */
  static List<UserModel> get students =>
      users.where((u) => u.isStudent).toList();

  static List<UserModel> get lecturers =>
      users.where((u) => u.isLecturer).toList();

  // ── Courses ───────────────────────────────────────────────────────────────

  static final CourseModel courseLTDD = CourseModel.full(
    id: 'c001',
    name: 'Lập trình Di động',
    code: 'IT4567',
    semester: 'HK2',
    academicYear: '2025-2026',
    lecturerIds: ['u004'],
    minGroupSize: 3,
    maxGroupSize: 5,
    description:
        'Xây dựng ứng dụng di động trên nền tảng Android và iOS với Flutter.',
    status: 'open',
    allowCustomTopic: true,
    createdAt: '2025-01-10',
  );

  static final CourseModel courseCSDL = CourseModel.full(
    id: 'c002',
    name: 'Cơ sở Dữ liệu',
    code: 'IT2345',
    semester: 'HK2',
    academicYear: '2024-2025',
    lecturerIds: ['u004'],
    minGroupSize: 2,
    maxGroupSize: 4,
    description: 'Thiết kế và quản trị cơ sở dữ liệu quan hệ với SQL Server.',
    status: 'open',
    allowCustomTopic: false,
    createdAt: '2025-01-10',
  );

  static final CourseModel coursePTTKHT = CourseModel.full(
    id: 'c003',
    name: 'Phân tích Thiết kế Hệ thống',
    code: 'IT3456',
    semester: 'HK1',
    academicYear: '2024-2025',
    lecturerIds: ['u004'],
    minGroupSize: 3,
    maxGroupSize: 5,
    description:
        'Phân tích yêu cầu, thiết kế kiến trúc và mô hình hệ thống phần mềm.',
    // status: 'completed' → môn học đã kết thúc, dùng để test UI hiển thị badge "Hoàn thành"
    status: 'completed',
    allowCustomTopic: false,
    createdAt: '2024-08-05',
  );

  static final CourseModel courseMHHT = CourseModel.full(
    id: 'c004',
    name: 'Deep learning',
    code: 'IT5678',
    semester: 'HK2',
    academicYear: '2024-2025',
    lecturerIds: ['u004'],
    minGroupSize: 3,
    maxGroupSize: 5,
    description: 'Các thuật toán học máy cơ bản và ứng dụng thực tế.',
    status: 'open',
    allowCustomTopic: true,
    createdAt: '2025-01-12',
  );

  // getter courses: danh sách tất cả môn học mock
  static List<CourseModel> get courses => [
    courseLTDD,
    courseCSDL,
    coursePTTKHT,
    courseMHHT,
  ];

  static final TopicModel topicFlutterShop = TopicModel.full(
    id: 't001',
    courseId: 'c001',
    title: 'Ứng dụng Bán hàng Trực tuyến',
    description:
        'Xây dựng ứng dụng thương mại điện tử với Flutter và Firebase, hỗ trợ thanh toán và quản lý đơn hàng.',
    technologies: ['Flutter', 'Firebase', 'Firestore', 'Stripe'],
    difficulty: 'medium',
    maxGroups: 3,
    // currentGroups: 1 → còn 2 chỗ trống (maxGroups - currentGroups = 2)
    currentGroups: 1,
    lecturerId: 'u004',
    status: 'available',
  );

  static final TopicModel topicFlutterChat = TopicModel.full(
    id: 't002',
    courseId: 'c001',
    title: 'Ứng dụng Nhắn tin Nhóm',
    description:
        'Hệ thống nhắn tin thời gian thực sử dụng Flutter và Socket.IO, hỗ trợ gửi file và hình ảnh.',
    technologies: ['Flutter', 'Socket.IO', 'Node.js', 'MongoDB'],
    difficulty: 'hard',
    maxGroups: 2,
    // currentGroups == maxGroups → status 'full', không thể đăng ký thêm
    currentGroups: 2,
    lecturerId: 'u004',
    status: 'full',
  );

  static final TopicModel topicQlSV = TopicModel.full(
    id: 't003',
    courseId: 'c002',
    title: 'Hệ thống Quản lý Sinh viên',
    description:
        'Thiết kế CSDL và xây dựng giao diện quản lý điểm, môn học, lớp học cho trường đại học.',
    technologies: ['SQL Server', 'C#', 'WinForms'],
    difficulty: 'easy',
    maxGroups: 4,
    currentGroups: 2,
    lecturerId: 'u004',
    status: 'available',
  );

  static final TopicModel topicFlutterMap = TopicModel.full(
    id: 't004',
    courseId: 'c001',
    title: 'Ứng dụng Bản đồ Trường học',
    description:
        'Ứng dụng tìm đường và chỉ dẫn trong khuôn viên trường sử dụng Google Maps và Flutter.',
    technologies: ['Flutter', 'Google Maps', 'Firebase'],
    difficulty: 'medium',
    maxGroups: 3,
    currentGroups: 0,
    lecturerId: 'u004',
    status: 'available',
  );

  static final TopicModel topicMlSentiment = TopicModel.full(
    id: 't005',
    courseId: 'c004',
    title: 'Phân tích Cảm xúc Bình luận Sản phẩm',
    description:
        'Xây dựng mô hình NLP phân loại cảm xúc bình luận sản phẩm trên Shopee.',
    technologies: ['Python', 'scikit-learn', 'BERT', 'FastAPI'],
    difficulty: 'hard',
    maxGroups: 2,
    currentGroups: 1,
    lecturerId: 'u004',
    status: 'available',
  );

  static final TopicModel topicEduApp = TopicModel.full(
    id: 't006',
    courseId: 'c001',
    title: 'Ứng dụng Học tiếng Anh Trực tuyến',
    description:
        'Ứng dụng học flashcard, trắc nghiệm và theo dõi tiến độ học tiếng Anh với Flutter.',
    technologies: ['Flutter', 'Firebase', 'Text-to-Speech'],
    difficulty: 'medium',
    maxGroups: 3,
    currentGroups: 0,
    lecturerId: 'u004',
    // isCustom: true → đề tài do sinh viên đề xuất, không phải từ giảng viên
    isCustom: true,
    status: 'available',
  );

  static final TopicModel topicInventory = TopicModel.full(
    id: 't007',
    courseId: 'c002',
    title: 'Hệ thống Quản lý Kho hàng',
    description:
        'CSDL quản lý nhập xuất kho, tồn kho, cảnh báo hết hàng với báo cáo thống kê.',
    technologies: ['MySQL', 'Java', 'Swing'],
    difficulty: 'easy',
    maxGroups: 4,
    currentGroups: 1,
    lecturerId: 'u004',
    status: 'available',
  );

  static final TopicModel topicFoodDelivery = TopicModel.full(
    id: 't008',
    courseId: 'c001',
    title: 'Ứng dụng Đặt đồ ăn Trực tuyến',
    description:
        'Ứng dụng đặt món ăn kết nối nhà hàng và khách hàng, tích hợp bản đồ và thanh toán.',
    technologies: ['Flutter', 'Firebase', 'Google Maps', 'VNPay'],
    difficulty: 'hard',
    maxGroups: 2,
    currentGroups: 0,
    lecturerId: 'u004',
    status: 'available',
  );

  // getter topics: tất cả đề tài
  static List<TopicModel> get topics => [
    topicFlutterShop,
    topicFlutterChat,
    topicQlSV,
    topicFlutterMap,
    topicMlSentiment,
    topicEduApp,
    topicInventory,
    topicFoodDelivery,
  ];

  /* topicsForCourse(): method lọc đề tài theo môn học.
     Nhận courseId, dùng .where() để lọc, .toList() để ra List.
     Đây là "filter pattern" phổ biến với Dart collections. */
  static List<TopicModel> topicsForCourse(String courseId) =>
      topics.where((t) => t.courseId == courseId).toList();

  // ── Groups ────────────────────────────────────────────────────────────────

  static final GroupModel groupAlpha = GroupModel.full(
    id: 'g001',
    name: 'Nhóm Alpha',
    courseId: 'c001',
    leaderId: 'u001',
    memberIds: ['u001', 'u002', 'u003'],
    inviteCode: 'ALPHA001',
    // status: 'registered' → nhóm đã đăng ký đề tài thành công
    status: 'registered',
    createdAt: '2025-02-01',
  );

  static final GroupModel groupBeta = GroupModel.full(
    id: 'g002',
    name: 'Nhóm Beta',
    courseId: 'c002',
    leaderId: 'u002',
    memberIds: ['u002', 'u003'],
    inviteCode: 'BETA0002',
    // status: 'forming' → nhóm đang tuyển thêm thành viên, chưa đăng ký
    status: 'forming',
    createdAt: '2025-02-05',
  );

  static final GroupModel groupGamma = GroupModel.full(
    id: 'g003',
    name: 'Nhóm Gamma',
    courseId: 'c004',
    leaderId: 'u001',
    memberIds: ['u001', 'u002', 'u003'],
    inviteCode: 'GAMM0003',
    status: 'forming',
    createdAt: '2025-02-10',
  );

  // getter groups: tất cả nhóm mock
  static List<GroupModel> get groups => [groupAlpha, groupBeta, groupGamma];

  // ── Group members ─────────────────────────────────────────────────────────

  /* groupMembers: getter trả về List tất cả quan hệ thành viên-nhóm.
     Khác với static final field: getter tạo List mới mỗi lần gọi.
     Ở đây ổn vì chỉ dùng để đọc dữ liệu, không cần cache. */
  static List<GroupMemberModel> get groupMembers => [
    GroupMemberModel.full(
      userId: 'u001',
      groupId: 'g001',
      role: 'leader',   // u001 là trưởng nhóm g001
      joinedAt: '2025-02-01',
    ),
    GroupMemberModel.full(
      userId: 'u002',
      groupId: 'g001',
      role: 'member',
      joinedAt: '2025-02-02',
    ),
    GroupMemberModel.full(
      userId: 'u003',
      groupId: 'g001',
      role: 'member',
      joinedAt: '2025-02-03',
    ),
    GroupMemberModel.full(
      userId: 'u002',
      groupId: 'g002',
      role: 'leader',   // u002 vừa là member g001 vừa là leader g002
      joinedAt: '2025-02-05',
    ),
    GroupMemberModel.full(
      userId: 'u003',
      groupId: 'g002',
      role: 'member',
      joinedAt: '2025-02-06',
    ),
  ];

  // ── Messages ──────────────────────────────────────────────────────────────

  // getter messages: tất cả tin nhắn của tất cả nhóm
  static List<MessageModel> get messages => [
    // Group Alpha chat
    MessageModel.full(
      id: 'm001',
      groupId: 'g001',
      senderId: 'u001',
      senderName: 'Nguyễn Văn A',
      content: 'Chào cả nhóm! Chúng ta bắt đầu làm đề tài nhé.',
      // createdAt: chuỗi ISO 8601 — chuẩn quốc tế biểu diễn ngày giờ
      createdAt: '2025-02-10T08:00:00',
    ),
    MessageModel.full(
      id: 'm002',
      groupId: 'g001',
      senderId: 'u002',
      senderName: 'Trần Thị B',
      content: 'Ok anh, em sẽ phụ trách phần UI.',
      createdAt: '2025-02-10T08:05:00',
    ),
    MessageModel.full(
      id: 'm003',
      groupId: 'g001',
      senderId: 'u003',
      senderName: 'Lê Hoàng C',
      content: 'Em làm phần Firebase và API.',
      createdAt: '2025-02-10T08:10:00',
    ),
    MessageModel.full(
      id: 'm004',
      groupId: 'g001',
      senderId: 'u001',
      senderName: 'Nguyễn Văn A',
      content: 'Tuần này chúng ta họp lúc 3h chiều thứ 4 nhé.',
      createdAt: '2025-02-11T14:00:00',
    ),
    MessageModel.full(
      id: 'm005',
      groupId: 'g001',
      senderId: 'u002',
      senderName: 'Trần Thị B',
      content: 'Dạ anh, em sẽ có mặt.',
      createdAt: '2025-02-11T14:02:00',
    ),
    // Group Beta chat
    MessageModel.full(
      id: 'm006',
      groupId: 'g002',
      senderId: 'u002',
      senderName: 'Trần Thị B',
      content: 'Nhóm mình chọn đề tài nào đây?',
      createdAt: '2025-02-06T09:00:00',
    ),
    MessageModel.full(
      id: 'm007',
      groupId: 'g002',
      senderId: 'u003',
      senderName: 'Lê Hoàng C',
      content: 'Em thích đề tài quản lý kho hàng.',
      createdAt: '2025-02-06T09:05:00',
    ),
    MessageModel.full(
      id: 'm008',
      groupId: 'g002',
      senderId: 'u002',
      senderName: 'Trần Thị B',
      content: 'Vậy mình đăng ký đề tài đó nhé.',
      createdAt: '2025-02-06T09:10:00',
    ),
    // Group Gamma chat
    MessageModel.full(
      id: 'm009',
      groupId: 'g003',
      senderId: 'u001',
      senderName: 'Nguyễn Văn A',
      content: 'Nhóm Gamma bắt đầu ngày nào?',
      createdAt: '2025-02-12T10:00:00',
    ),
    MessageModel.full(
      id: 'm010',
      groupId: 'g003',
      senderId: 'u002',
      senderName: 'Trần Thị B',
      content: 'Tuần sau anh ơi, em đang ôn thi.',
      createdAt: '2025-02-12T10:15:00',
    ),
  ];

  /* messagesForGroup(): lọc tin nhắn theo nhóm.
     (m) => m.groupId == groupId: lambda so sánh groupId của mỗi message.
     Dùng trong GroupChatScreen để chỉ lấy tin nhắn của nhóm hiện tại. */
  static List<MessageModel> messagesForGroup(String groupId) =>
      messages.where((m) => m.groupId == groupId).toList();

  // ── Tasks ─────────────────────────────────────────────────────────────────

  // getter tasks: tất cả nhiệm vụ của tất cả nhóm
  static List<TaskModel> get tasks => [
    TaskModel.full(
      id: 'tk001',
      groupId: 'g001',
      title: 'Thiết kế giao diện màn hình đăng nhập',
      description:
          'Tạo wireframe và implement màn hình Login theo Material Design 3.',
      assigneeIds: ['u002'],
      priority: 'high',
      status: 'done',   // đã hoàn thành
      dueDate: '2025-02-15',
    ),
    TaskModel.full(
      id: 'tk002',
      groupId: 'g001',
      title: 'Kết nối Firebase Authentication',
      description: 'Cài đặt đăng nhập bằng Email/Password và Google Sign-In.',
      assigneeIds: ['u003'],
      priority: 'high',
      status: 'in_progress',  // đang thực hiện
      dueDate: '2025-02-20',
    ),
    TaskModel.full(
      id: 'tk003',
      groupId: 'g001',
      title: 'Xây dựng màn hình danh sách sản phẩm',
      description: 'ListView/GridView hiển thị sản phẩm từ Firestore.',
      assigneeIds: ['u001', 'u002'],  // giao cho 2 người cùng làm
      priority: 'medium',
      status: 'in_progress',
      dueDate: '2025-02-25',
    ),
    TaskModel.full(
      id: 'tk004',
      groupId: 'g001',
      title: 'Tích hợp thanh toán VNPay',
      description: 'Kết nối API VNPay để xử lý thanh toán đơn hàng.',
      assigneeIds: ['u001'],
      priority: 'high',
      status: 'todo',   // chưa bắt đầu
      dueDate: '2025-03-05',
    ),
    TaskModel.full(
      id: 'tk005',
      groupId: 'g001',
      title: 'Viết unit test cho AuthService',
      description: 'Đảm bảo độ phủ 80% cho các luồng xác thực.',
      assigneeIds: ['u003'],
      priority: 'low',
      status: 'todo',
      dueDate: '2025-03-10',
    ),
    TaskModel.full(
      id: 'tk006',
      groupId: 'g002',
      title: 'Thiết kế ERD cơ sở dữ liệu',
      description: 'Vẽ sơ đồ ERD cho hệ thống quản lý kho hàng.',
      assigneeIds: ['u002'],
      priority: 'high',
      status: 'done',
      dueDate: '2025-02-12',
    ),
    TaskModel.full(
      id: 'tk007',
      groupId: 'g002',
      title: 'Tạo các bảng SQL và dữ liệu mẫu',
      description: 'Script tạo bảng và insert dữ liệu mẫu để test.',
      assigneeIds: ['u002', 'u003'],
      priority: 'medium',
      status: 'in_progress',
      dueDate: '2025-02-18',
    ),
    TaskModel.full(
      id: 'tk008',
      groupId: 'g002',
      title: 'Viết báo cáo tuần 1',
      description: 'Tổng hợp tiến độ và viết báo cáo nộp cho giảng viên.',
      assigneeIds: ['u003'],
      priority: 'low',
      status: 'done',
      dueDate: '2025-02-14',
    ),
    TaskModel.full(
      id: 'tk009',
      groupId: 'g003',
      title: 'Tìm hiểu dataset phân tích cảm xúc',
      description: 'Tìm và tiền xử lý dataset bình luận sản phẩm Shopee.',
      assigneeIds: ['u001'],
      priority: 'high',
      status: 'todo',
      dueDate: '2025-02-28',
    ),
    TaskModel.full(
      id: 'tk010',
      groupId: 'g003',
      title: 'Cài đặt môi trường Python và thư viện',
      description: 'Setup venv, cài đặt scikit-learn, transformers, fastapi.',
      assigneeIds: ['u002'],
      priority: 'medium',
      status: 'todo',
      dueDate: '2025-02-20',
    ),
  ];

  /* tasksForGroup(): lọc task theo nhóm.
     (t) => t.groupId == groupId: arrow function (lambda) ngắn gọn. */
  static List<TaskModel> tasksForGroup(String groupId) =>
      tasks.where((t) => t.groupId == groupId).toList();

  // ── Registrations ─────────────────────────────────────────────────────────

  // getter registrations: tất cả đơn đăng ký
  static List<RegistrationModel> get registrations => [
    RegistrationModel.full(
      id: 'r001',
      groupId: 'g001',
      topicId: 't001',
      courseId: 'c001',
      status: 'approved',   // đã được duyệt
      description: 'Nhóm chúng tôi có kinh nghiệm Flutter và Firebase.',
      reviewedBy: 'u004',
      submittedAt: '2025-02-05',
      reviewedAt: '2025-02-07',
    ),
    RegistrationModel.full(
      id: 'r002',
      groupId: 'g002',
      topicId: 't007',
      courseId: 'c002',
      status: 'pending',    // đang chờ giảng viên duyệt
      description: 'Nhóm muốn thực hiện hệ thống quản lý kho hàng nhỏ.',
      submittedAt: '2025-02-08',
    ),
    RegistrationModel.full(
      id: 'r003',
      groupId: 'g001',
      topicId: 't002',
      courseId: 'c001',
      status: 'rejected',   // bị từ chối
      description: 'Đề xuất ban đầu trước khi chọn đề tài chính thức.',
      rejectionReason: 'Đề tài đã đủ nhóm đăng ký, vui lòng chọn đề tài khác.',
      reviewedBy: 'u004',
      submittedAt: '2025-02-01',
      reviewedAt: '2025-02-03',
    ),
  ];

  // ── Notifications ─────────────────────────────────────────────────────────

  // getter notifications: tất cả thông báo của tất cả user
  static List<NotificationModel> get notifications => [
    NotificationModel.full(
      id: 'n001',
      userId: 'u001',
      title: 'Đăng ký đề tài được duyệt',
      body: 'Nhóm Alpha đã được duyệt đề tài "Ứng dụng Bán hàng Trực tuyến".',
      type: 'registration',
      referenceId: 'r001',
      isRead: false,  // chưa đọc → hiển thị badge
      createdAt: '2025-02-07T10:00:00',
    ),
    NotificationModel.full(
      id: 'n002',
      userId: 'u001',
      title: 'Thành viên mới tham gia nhóm',
      body: 'Trần Thị B đã tham gia Nhóm Alpha.',
      type: 'group_invite',
      referenceId: 'g001',
      isRead: false,
      createdAt: '2025-02-02T09:30:00',
    ),
    NotificationModel.full(
      id: 'n003',
      userId: 'u001',
      title: 'Nhiệm vụ mới được giao',
      body: 'Bạn được giao nhiệm vụ "Xây dựng màn hình danh sách sản phẩm".',
      type: 'task',
      referenceId: 'tk003',
      isRead: true,   // đã đọc → không hiển thị badge
      createdAt: '2025-02-15T14:00:00',
    ),
    NotificationModel.full(
      id: 'n004',
      userId: 'u002',
      title: 'Lời mời tham gia nhóm',
      body: 'Nguyễn Văn A mời bạn tham gia Nhóm Alpha.',
      type: 'group_invite',
      referenceId: 'g001',
      isRead: true,
      createdAt: '2025-02-01T08:00:00',
    ),
    NotificationModel.full(
      id: 'n005',
      userId: 'u002',
      title: 'Nhắc nhở nộp báo cáo',
      body: 'Hạn kiểm tuần 2 cần được nộp trước 23:59 thứ 6.',
      type: 'system',
      referenceId: '',  // thông báo hệ thống không cần referenceId
      isRead: false,
      createdAt: '2025-02-13T07:00:00',
    ),
    NotificationModel.full(
      id: 'n006',
      userId: 'u001',
      title: 'Đề tài bị từ chối',
      body: 'Đề xuất đề tài "Ứng dụng Nhắn tin Nhóm" bị từ chối.',
      type: 'registration',
      referenceId: 'r003',
      isRead: true,
      createdAt: '2025-02-03T16:00:00',
    ),
    NotificationModel.full(
      id: 'n007',
      userId: 'u003',
      title: 'Tin nhắn mới trong nhóm',
      body: 'Nguyễn Văn A: "Tuần này chúng ta họp lúc 3h chiều thứ 4 nhé."',
      type: 'chat',
      referenceId: 'g001',
      isRead: false,
      createdAt: '2025-02-11T14:00:00',
    ),
    NotificationModel.full(
      id: 'n008',
      userId: 'u001',
      title: 'Hệ thống bảo trì',
      body: 'Hệ thống sẽ bảo trì từ 02:00 đến 04:00 ngày 15/03/2025.',
      type: 'system',
      referenceId: '',
      isRead: false,
      createdAt: '2025-03-14T20:00:00',
    ),
  ];

  /* notificationsForUser(): lọc thông báo theo user.
     Dùng trong màn hình thông báo để chỉ hiển thị thông báo của user hiện tại. */
  static List<NotificationModel> notificationsForUser(String userId) =>
      notifications.where((n) => n.userId == userId).toList();

  /* unreadCountForUser(): đếm số thông báo chưa đọc của user.
     Dùng để hiển thị badge số trên icon notification.
     .where(): lọc chưa đọc → .length: đếm số phần tử. */
  static int unreadCountForUser(String userId) =>
      notificationsForUser(userId).where((n) => n.isUnread).length;

  // ── Friendships ───────────────────────────────────────────────────────────

  // getter friendships: tất cả quan hệ bạn bè
  static List<FriendshipModel> get friendships => [
    FriendshipModel.full(
      id: 'f001',
      senderId: 'u001',
      receiverId: 'u002',
      status: FriendshipStatus.accepted,   // u001 và u002 là bạn bè
      createdAt: DateTime.parse('2025-01-15'),
    ),
    FriendshipModel.full(
      id: 'f002',
      senderId: 'u001',
      receiverId: 'u003',
      status: FriendshipStatus.accepted,   // u001 và u003 là bạn bè
      createdAt: DateTime.parse('2025-01-20'),
    ),
    FriendshipModel.full(
      id: 'f003',
      senderId: 'u003',
      receiverId: 'u002',
      status: FriendshipStatus.pending,    // u003 gửi lời mời, u002 chưa trả lời
      createdAt: DateTime.parse('2025-02-01'),
    ),
  ];

  // ── Peer reviews ──────────────────────────────────────────────────────────

  // getter peerReviews: tất cả đánh giá đồng nghiệp
  static List<PeerReviewModel> get peerReviews => [
    PeerReviewModel.full(
      id: 'pr001',
      groupId: 'g001',
      courseId: 'course001',
      reviewerId: 'u002',   // u002 đánh giá u001
      revieweeId: 'u001',
      contribution: 5,
      cooperation: 5,
      punctuality: 4,
      comment: 'Anh A làm nhóm trưởng rất tốt, phân công rõ ràng.',
      createdAt: DateTime(2025, 3, 1),
    ),
    PeerReviewModel.full(
      id: 'pr002',
      groupId: 'g001',
      courseId: 'course001',
      reviewerId: 'u001',   // u001 đánh giá u002
      revieweeId: 'u002',
      contribution: 4,
      cooperation: 5,
      punctuality: 5,
      comment: 'Bạn B làm UI đẹp, luôn hoàn thành đúng hạn.',
      createdAt: DateTime(2025, 3, 1),
    ),
  ];
}
