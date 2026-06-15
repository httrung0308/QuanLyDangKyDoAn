/* UserModel: class đại diện cho dữ liệu người dùng trong hệ thống.
   Dùng để lưu thông tin sinh viên, giảng viên và admin.
   Áp dụng kỹ thuật "encapsulation" (đóng gói) bằng cách ẩn các field
   với prefix gạch dưới (_) và cung cấp getter/setter để kiểm soát truy cập. */
class UserModel {
  // Private fields: tên bắt đầu bằng '_' nghĩa là chỉ dùng được trong class này.
  // Bên ngoài class KHÔNG thể ghi trực tiếp vào _id, _email, v.v.
  String _id;
  String _email;
  String _displayName;
  String _role; // 'student' | 'lecturer' | 'admin'
  String _phone;
  String _avatarUrl;
  bool _isActive;
  bool _mustChangePassword; // buộc đổi mật khẩu ở lần đầu đăng nhập (lecturer)

  // Các field riêng cho sinh viên (chỉ có ý nghĩa khi role == 'student')
  String _mssv;
  String _dateOfBirth;
  String _faculty;
  String _className;
  String _academicYear;

  /* Default constructor (constructor mặc định):
     Khởi tạo một UserModel rỗng với các giá trị mặc định.
     Cú pháp `: field = value` là "initializer list" — chạy TRƯỚC thân constructor.
     Thường dùng khi cần 1 object rỗng trước khi có dữ liệu thật. */
  UserModel()
    : _id = '',
      _email = '',
      _displayName = '',
      _role = 'student',
      _phone = '',
      _avatarUrl = '',
      _isActive = true,
      _mustChangePassword = false,
      _mssv = '',
      _dateOfBirth = '',
      _faculty = '',
      _className = '',
      _academicYear = '';

  /* Named constructor (constructor có tên) UserModel.student():
     Dart cho phép tạo nhiều constructor bằng cú pháp ClassName.name().
     Constructor này chuyên để tạo object với role = 'student'.
     Tham số có `required` bắt buộc phải truyền, tham số có `= giá trị` thì tuỳ chọn.
     Dùng cú pháp { } để làm tham số đặt tên (named parameters) — tiện khi gọi. */
  UserModel.student({
    required String id,
    required String email,
    required String displayName,
    String phone = '',
    String avatarUrl = '',
    bool isActive = true,
    bool mustChangePassword = false,
    String mssv = '',
    String dateOfBirth = '',
    String faculty = '',
    String className = '',
    String academicYear = '',
    // Phần sau dấu ':' là initializer list: gán giá trị cho từng private field
  }) : _id = id,
       _email = email,
       _displayName = displayName,
       // role luôn là 'student' — người dùng không thể truyền role khác qua constructor này
       _role = 'student',
       _phone = phone,
       _avatarUrl = avatarUrl,
       _isActive = isActive,
       _mustChangePassword = mustChangePassword,
       _mssv = mssv,
       _dateOfBirth = dateOfBirth,
       _faculty = faculty,
       _className = className,
       _academicYear = academicYear;

  // Named constructor cho giảng viên: cố định role = 'lecturer',
  // không có các field mssv/studentCard vì giảng viên không cần.
  UserModel.lecturer({
    required String id,
    required String email,
    required String displayName,
    String phone = '',
    String avatarUrl = '',
    String faculty = '',
    bool isActive = true,
    bool mustChangePassword = false,
  }) : _id = id,
       _email = email,
       _displayName = displayName,
       _role = 'lecturer',
       _phone = phone,
       _avatarUrl = avatarUrl,
       _isActive = isActive,
       _mustChangePassword = mustChangePassword,
       // Các field sinh viên để rỗng vì admin/giảng viên không cần
       _mssv = '',
       _dateOfBirth = '',
       _faculty = faculty,
       _className = '',
       _academicYear = '';

  // Named constructor cho admin: ít tham số nhất, isActive luôn là true
  UserModel.admin({
    required String id,
    required String email,
    required String displayName,
    String phone = '',
    String avatarUrl = '',
    String faculty = '',
    bool isActive = true,
    bool mustChangePassword = false,
  }) : _id = id,
       _email = email,
       _displayName = displayName,
       _role = 'admin',
       _phone = phone,
       _avatarUrl = avatarUrl,
       _isActive = isActive,
       _mustChangePassword = mustChangePassword,
       _mssv = '',
       _dateOfBirth = '',
       _faculty = faculty,
       _className = '',
       _academicYear = '';

  /* Getters: cho phép đọc giá trị private field từ bên ngoài class.
     Cú pháp: `Type get tenGetter => _privateField;`
     Bên ngoài dùng: user.id, user.email, ... (như truy cập thuộc tính thông thường) */
  String get id => _id;
  String get email => _email;
  String get displayName => _displayName;
  String get role => _role;
  String get phone => _phone;
  String get avatarUrl => _avatarUrl;
  bool get isActive => _isActive;
  bool get mustChangePassword => _mustChangePassword;
  String get mssv => _mssv;
  String get dateOfBirth => _dateOfBirth;
  String get faculty => _faculty;
  String get className => _className;
  String get academicYear => _academicYear;

  // Computed getters (getter tính toán): không lưu data, tự suy ra từ _role
  // Tiện lợi khi viết điều kiện: if (user.isStudent) { ... }
  bool get isStudent => _role == 'student';
  bool get isLecturer => _role == 'lecturer';
  bool get isAdmin => _role == 'admin';

  /* Setters với validation (kiểm tra dữ liệu trước khi gán):
     Cú pháp: `set tenSetter(Type value) { ... }`
     Lợi ích: ngăn chặn dữ liệu sai lọt vào object.
     Ví dụ: email phải chứa '@', displayName không được rỗng. */
  set email(String value) {
    // Chỉ cập nhật email nếu có ký tự '@' (kiểm tra cơ bản)
    if (value.contains('@')) _email = value;
  }

  set displayName(String value) {
    // Không cho phép đặt tên rỗng
    if (value.isNotEmpty) _displayName = value;
  }

  set role(String value) {
    // Chỉ chấp nhận 3 giá trị hợp lệ, dùng List.contains() để kiểm tra
    if (['student', 'lecturer', 'admin'].contains(value)) _role = value;
  }

  // Setters đơn giản: không cần validation, gán thẳng
  set phone(String value) => _phone = value;
  set avatarUrl(String value) => _avatarUrl = value;
  set isActive(bool value) => _isActive = value;
  set mustChangePassword(bool value) => _mustChangePassword = value;
  set mssv(String value) => _mssv = value;
  set dateOfBirth(String value) => _dateOfBirth = value;
  set faculty(String value) => _faculty = value;
  set className(String value) => _className = value;
  set academicYear(String value) => _academicYear = value;

  // fromFirestore: tạo UserModel từ dữ liệu Firestore document
  // static factory vì cần chọn constructor theo role
  // NOTE: handle both 'displayName' and 'name' fields for backwards compatibility
  // (Cloud Function may store lecturer name as 'name' instead of 'displayName')
  static UserModel fromFirestore(Map<String, dynamic> data, String id) {
    final role = data['role'] as String? ?? 'student';
    // Try 'displayName' first, fallback to 'name' for lecturers created via Cloud Function
    final displayName =
        data['displayName'] as String? ?? data['name'] as String? ?? '';
    switch (role) {
      case 'lecturer':
        return UserModel.lecturer(
          id: id,
          email: data['email'] ?? '',
          displayName: displayName,
          phone: data['phone'] ?? '',
          avatarUrl: data['avatarUrl'] ?? '',
          isActive: data['isActive'] ?? true,
          mustChangePassword: data['mustChangePassword'] ?? false,
        );
      case 'admin':
        return UserModel.admin(
          id: id,
          email: data['email'] ?? '',
          displayName: displayName,
          phone: data['phone'] ?? '',
          avatarUrl: data['avatarUrl'] ?? '',
          isActive: data['isActive'] ?? true,
          mustChangePassword: data['mustChangePassword'] ?? false,
        );
      default:
        return UserModel.student(
          id: id,
          email: data['email'] ?? '',
          displayName: displayName,
          phone: data['phone'] ?? '',
          avatarUrl: data['avatarUrl'] ?? '',
          isActive: data['isActive'] ?? true,
          mustChangePassword: data['mustChangePassword'] ?? false,
          mssv: data['mssv'] ?? '',
          dateOfBirth: data['dateOfBirth'] ?? '',
          faculty: data['faculty'] ?? '',
          className: data['className'] ?? '',
          academicYear: data['academicYear'] ?? '',
        );
    }
  }

  // toFirestore: chuyển UserModel thành Map để ghi lên Firestore
  // Không bao gồm 'createdAt' — UserService tự thêm khi tạo mới
  Map<String, dynamic> toFirestore() => {
    'email': _email,
    'displayName': _displayName,
    'role': _role,
    'phone': _phone,
    'avatarUrl': _avatarUrl,
    'isActive': _isActive,
    'mustChangePassword': _mustChangePassword,
    'mssv': _mssv,
    'dateOfBirth': _dateOfBirth,
    'faculty': _faculty,
    'className': _className,
    'academicYear': _academicYear,
  };

  /* @override toString(): ghi đè method mặc định của class Object trong Dart.
     Mặc định toString() trả về "Instance of 'UserModel'" — không có ích.
     Sau khi override, print(user) sẽ hiển thị thông tin dễ đọc hơn.
     Hữu ích khi debug. String interpolation: '$variable' nhúng biến vào chuỗi. */
  @override
  String toString() =>
      'UserModel(id: $_id, displayName: $_displayName, role: $_role, email: $_email)';
}
