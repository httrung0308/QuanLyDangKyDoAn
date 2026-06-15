import 'user_model.dart';

/* GroupModel: class đại diện cho một nhóm sinh viên trong hệ thống.
   Nhóm có trưởng nhóm (leader), các thành viên (members), mã mời (inviteCode),
   và thuộc về một môn học cụ thể. Trạng thái chuyển từ 'forming' → 'registered' → 'completed'. */
class GroupModel {
  // Private fields
  String _id;
  String _name;
  String _courseId; // ID của môn học nhóm tham gia
  String _leaderId; // ID của sinh viên làm trưởng nhóm
  // List<String>: danh sách ID tất cả thành viên (kể cả leader)
  List<String> _memberIds;
  List<UserModel> _memberSummaries;
  int? _memberCount;
  String _inviteCode; // Mã mời 8 ký tự để người khác tham gia nhóm
  String _status; // 'forming' | 'registered' | 'completed'
  String _createdAt;

  // Default constructor: nhóm rỗng, trạng thái ban đầu là 'forming' (đang hình thành)
  GroupModel()
    : _id = '',
      _name = '',
      _courseId = '',
      _leaderId = '',
      _memberIds = [],
      _memberSummaries = [],
      _memberCount = null,
      _inviteCode = '',
      _status = 'forming',
      _createdAt = '';

  /* Named constructor .full(): tạo nhóm với đầy đủ dữ liệu.
     leaderId và courseId là bắt buộc vì nhóm phải có trưởng và thuộc môn học. */
  GroupModel.full({
    required String id,
    required String name,
    required String courseId,
    required String leaderId,
    List<String> memberIds = const [],
    List<UserModel> memberSummaries = const [],
    int? memberCount,
    String inviteCode = '',
    String status = 'forming',
    String createdAt = '',
  }) : _id = id,
       _name = name,
       _courseId = courseId,
       _leaderId = leaderId,
       // List.from(): tạo bản sao để tránh shared reference với list truyền vào
       _memberIds = List<String>.from(memberIds),
       _memberSummaries = List<UserModel>.from(memberSummaries),
       _memberCount = memberCount,
       _inviteCode = inviteCode,
       _status = status,
       _createdAt = createdAt;

  // Getters: cho phép đọc dữ liệu từ bên ngoài
  String get id => _id;
  String get name => _name;
  String get courseId => _courseId;
  String get leaderId => _leaderId;
  // List.unmodifiable(): bảo vệ danh sách thành viên, code ngoài không thể sửa trực tiếp
  List<String> get memberIds => List.unmodifiable(_memberIds);
  List<UserModel> get memberSummaries => List.unmodifiable(_memberSummaries);
  String get inviteCode => _inviteCode;
  String get status => _status;
  String get createdAt => _createdAt;

  // Computed getters: tính từ dữ liệu có sẵn
  // memberCount: số thành viên hiện tại, dùng .length của List
  int get memberCount => _memberCount ?? _memberIds.length;
  bool get isForming => _status == 'forming';
  bool get isRegistered => _status == 'registered';

  // Setters với validation
  set name(String value) {
    // Tên nhóm không được để trống
    if (value.isNotEmpty) _name = value;
  }

  set leaderId(String value) {
    // ID trưởng nhóm không được rỗng
    if (value.isNotEmpty) _leaderId = value;
  }

  set inviteCode(String value) {
    // Mã mời phải đúng 8 ký tự
    if (value.length == 8) _inviteCode = value;
  }

  set status(String value) {
    // Chỉ chấp nhận 3 trạng thái hợp lệ theo vòng đời của nhóm
    if (['forming', 'registered', 'completed'].contains(value)) _status = value;
  }

  /* Method addMember(): thêm thành viên vào nhóm.
     Kiểm tra để tránh thêm cùng 1 người 2 lần (dùng contains). */
  void addMember(String userId) {
    if (!_memberIds.contains(userId)) _memberIds.add(userId);
  }

  // Method removeMember(): xoá thành viên khỏi nhóm
  void removeMember(String userId) => _memberIds.remove(userId);

  // Method hasMember(): kiểm tra xem user có phải thành viên nhóm không
  bool hasMember(String userId) => _memberIds.contains(userId);

  // fromFirestore: tạo GroupModel từ Firestore document data
  static GroupModel fromFirestore(Map<String, dynamic> data, String id) {
    return GroupModel.full(
      id: id,
      name: data['name'] ?? '',
      courseId: data['courseId'] ?? '',
      leaderId: data['leaderId'] ?? '',
      memberIds: List<String>.from(data['memberIds'] ?? []),
      memberSummaries: const [],
      memberCount: (data['memberCount'] as num?)?.toInt(),
      inviteCode: data['inviteCode'] ?? '',
      status: data['status'] ?? 'forming',
      createdAt: data['createdAt']?.toString() ?? '',
    );
  }

  // toFirestore: chuyển GroupModel thành Map để ghi lên Firestore
  Map<String, dynamic> toFirestore() => {
    'name': _name,
    'courseId': _courseId,
    'leaderId': _leaderId,
    'memberIds': _memberIds,
    'inviteCode': _inviteCode,
    'status': _status,
  };

  // @override toString(): thông tin ngắn gọn để debug
  @override
  String toString() =>
      'GroupModel(id: $_id, name: $_name, courseId: $_courseId, status: $_status, members: ${_memberIds.length})';
}
