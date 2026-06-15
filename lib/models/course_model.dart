import 'course_milestone_model.dart';

/* CourseModel: class đại diện cho một môn học (course) trong hệ thống.
   Chứa thông tin như tên môn, mã môn, học kỳ, danh sách giảng viên,
   giới hạn kích thước nhóm, trạng thái mở/đóng đăng ký, v.v. */
class CourseModel {
  // Private fields: ẩn dữ liệu bên trong, chỉ truy cập qua getter/setter
  String _id;
  String _name;
  String _code;
  String _semester;
  String _academicYear;
  String _faculty;
  // List<String>: danh sách ID giảng viên phụ trách môn học này
  List<String> _lecturerIds;
  int _minGroupSize;
  int _maxGroupSize;
  String _description;
  String _status; // 'open' | 'closed' | 'completed'
  bool _allowCustomTopic;
  List<CourseMilestoneModel> _milestones;
  String _createdAt;
  // enrolledMssv: danh sách MSSV của sinh viên được đăng ký môn này.
  // Giảng viên upload file Excel, hệ thống extract mssv và lưu vào đây.
  // Sinh viên chỉ thấy môn học khi mssv của họ nằm trong danh sách này.
  List<String> _enrolledMssv;

  // Default constructor: tạo môn học rỗng với giá trị mặc định hợp lý
  CourseModel()
    : _id = '',
      _name = '',
      _code = '',
      _semester = 'HK1',
      _academicYear = '',
      _faculty = '',
      // [] là List rỗng — không có giảng viên nào ban đầu
      _lecturerIds = [],
      _minGroupSize = 3,
      _maxGroupSize = 5,
      _description = '',
      _status = 'open',
      _allowCustomTopic = false,
      _milestones = [],
      _createdAt = '',
      _enrolledMssv = [];

  /* Named constructor .full(): dùng khi đã có đầy đủ dữ liệu để tạo object.
     `const []` là List rỗng bất biến — an toàn để dùng làm giá trị mặc định
     vì nếu dùng `[]` (mutable) làm default, tất cả callers sẽ dùng chung 1 list. */
  CourseModel.full({
    required String id,
    required String name,
    required String code,
    String semester = 'HK1',
    String academicYear = '',
    String faculty = '',
    List<String> lecturerIds = const [],
    int minGroupSize = 3,
    int maxGroupSize = 5,
    String description = '',
    String status = 'open',
    bool allowCustomTopic = false,
    List<CourseMilestoneModel> milestones = const [],
    String createdAt = '',
    List<String> enrolledMssv = const [],
  }) : _id = id,
       _name = name,
       _code = code,
       _semester = semester,
       _academicYear = academicYear,
       _faculty = faculty,
       // List.from(): tạo bản sao mới của list truyền vào — tránh shared reference
       _lecturerIds = List<String>.from(lecturerIds),
       _minGroupSize = minGroupSize,
       _maxGroupSize = maxGroupSize,
       _description = description,
       _status = status,
       _allowCustomTopic = allowCustomTopic,
       _milestones = List<CourseMilestoneModel>.from(milestones),
       _createdAt = createdAt,
       _enrolledMssv = List<String>.from(enrolledMssv);

  // Getters: cung cấp quyền đọc (read-only) cho các private field
  String get id => _id;
  String get name => _name;
  String get code => _code;
  String get semester => _semester;
  String get academicYear => _academicYear;
  String get faculty => _faculty;
  // List.unmodifiable(): trả về view bất biến — bên ngoài không thể .add()/.remove()
  // Đây là cách bảo vệ _lecturerIds khỏi bị sửa trực tiếp từ bên ngoài
  List<String> get lecturerIds => List.unmodifiable(_lecturerIds);
  int get minGroupSize => _minGroupSize;
  int get maxGroupSize => _maxGroupSize;
  String get description => _description;
  String get status => _status;
  bool get allowCustomTopic => _allowCustomTopic;
  List<CourseMilestoneModel> get milestones => List.unmodifiable(_milestones);
  String get createdAt => _createdAt;

  // enrolledMssv getter: danh sách MSSV sinh viên được đăng ký môn học này
  List<String> get enrolledMssv => List.unmodifiable(_enrolledMssv);
  // Backward-compatible alias for older UI code; values are MSSV, not class names.
  List<String> get enrolledClasses => List.unmodifiable(_enrolledMssv);

  // Computed getter: tiện dùng thay vì viết course.status == 'open' mỗi lần
  bool get isOpen => _status == 'open';

  String get groupSizeLabel {
    if (_minGroupSize == _maxGroupSize) return '$_minGroupSize SV/nhóm';
    return '$_minGroupSize-$_maxGroupSize SV/nhóm';
  }

  // Setters với validation: chỉ cho phép cập nhật khi dữ liệu hợp lệ
  set name(String value) {
    // Tên môn học không được rỗng
    if (value.isNotEmpty) _name = value;
  }

  set code(String value) {
    // Mã môn học không được rỗng
    if (value.isNotEmpty) _code = value;
  }

  // Setters đơn giản không cần validation
  set semester(String value) => _semester = value;
  set academicYear(String value) => _academicYear = value;
  set faculty(String value) => _faculty = value;
  set description(String value) => _description = value;
  set allowCustomTopic(bool value) => _allowCustomTopic = value;
  set milestones(List<CourseMilestoneModel> value) =>
      _milestones = List<CourseMilestoneModel>.from(value);

  set status(String value) {
    // Chỉ chấp nhận 3 trạng thái hợp lệ
    if (['open', 'closed', 'completed'].contains(value)) _status = value;
  }

  set minGroupSize(int value) {
    // Kích thước nhóm tối thiểu phải > 0
    if (value > 0) _minGroupSize = value;
  }

  set maxGroupSize(int value) {
    // Kích thước tối đa phải >= tối thiểu (tránh logic vô nghĩa)
    if (value >= _minGroupSize) _maxGroupSize = value;
  }

  /* Method addLecturer(): thêm giảng viên vào môn học.
     Kiểm tra trước khi thêm để tránh trùng lặp (một giảng viên chỉ cần 1 lần). */
  void addLecturer(String lecturerId) {
    // contains(): kiểm tra xem ID đã có trong list chưa
    if (!_lecturerIds.contains(lecturerId)) _lecturerIds.add(lecturerId);
  }

  // Method removeLecturer(): xoá giảng viên khỏi môn học
  void removeLecturer(String lecturerId) => _lecturerIds.remove(lecturerId);

  // fromFirestore: tạo CourseModel từ dữ liệu Firestore document
  static CourseModel fromFirestore(Map<String, dynamic> data, String id) {
    return CourseModel.full(
      id: id,
      name: data['name'] ?? '',
      code: data['code'] ?? '',
      semester: data['semester'] ?? 'HK1',
      academicYear: data['academicYear'] ?? '',
      faculty: data['faculty'] ?? '',
      lecturerIds: List<String>.from(data['lecturerIds'] ?? []),
      minGroupSize: (data['minGroupSize'] as num?)?.toInt() ?? 3,
      maxGroupSize: (data['maxGroupSize'] as num?)?.toInt() ?? 5,
      description: data['description'] ?? '',
      status: data['status'] ?? 'open',
      allowCustomTopic: data['allowCustomTopic'] ?? false,
      milestones: (data['milestones'] as List? ?? const [])
          .whereType<Map>()
          .map(
            (e) => CourseMilestoneModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      createdAt: data['createdAt']?.toString() ?? '',
      enrolledMssv: List<String>.from(data['enrolledMssv'] ?? []),
    );
  }

  // toFirestore: chuyển CourseModel thành Map để ghi lên Firestore
  Map<String, dynamic> toFirestore() => {
    'name': _name,
    'code': _code,
    'semester': _semester,
    'academicYear': _academicYear,
    'faculty': _faculty,
    'lecturerIds': _lecturerIds,
    'minGroupSize': _minGroupSize,
    'maxGroupSize': _maxGroupSize,
    'description': _description,
    'status': _status,
    'allowCustomTopic': _allowCustomTopic,
    'milestones': _milestones.map((e) => e.toJson()).toList(),
    'enrolledMssv': _enrolledMssv,
  };

  // @override toString(): hiển thị thông tin môn học dạng chuỗi dễ đọc
  @override
  String toString() =>
      'CourseModel(id: $_id, name: $_name, code: $_code, semester: $_semester, status: $_status)';
}
