/* GroupMemberModel: class đại diện cho quan hệ "thành viên - nhóm".
   Lưu thông tin ai đó thuộc nhóm nào, với vai trò gì và tham gia lúc nào.
   Đây là dạng "join model" — kết nối giữa UserModel và GroupModel. */
class GroupMemberModel {
  // Private fields
  String _userId;  // ID của người dùng (tham chiếu đến UserModel)
  String _groupId; // ID của nhóm (tham chiếu đến GroupModel)
  String _role;    // 'leader' | 'member' — vai trò trong nhóm
  String _joinedAt; // Thời điểm người dùng tham gia nhóm (dạng chuỗi ngày)

  // Default constructor: thành viên rỗng, vai trò mặc định là 'member'
  GroupMemberModel()
    : _userId = '',
      _groupId = '',
      _role = 'member',
      _joinedAt = '';

  /* Named constructor .full(): tạo quan hệ thành viên-nhóm đầy đủ.
     userId và groupId là bắt buộc vì đây là 2 khoá chính của quan hệ.
     role mặc định 'member' vì phần lớn người tham gia là thành viên thường. */
  GroupMemberModel.full({
    required String userId,
    required String groupId,
    String role = 'member',
    String joinedAt = '',
  }) : _userId = userId,
       _groupId = groupId,
       _role = role,
       _joinedAt = joinedAt;

  // Getters: cho phép đọc từng field
  String get userId => _userId;
  String get groupId => _groupId;
  String get role => _role;
  String get joinedAt => _joinedAt;

  // Computed getter: tiện kiểm tra vai trò trong UI (if member.isLeader {...})
  bool get isLeader => _role == 'leader';

  set role(String value) {
    // Chỉ chấp nhận 2 vai trò hợp lệ: trưởng nhóm hoặc thành viên
    if (['leader', 'member'].contains(value)) _role = value;
  }

  // Setter đơn giản: cập nhật ngày tham gia
  set joinedAt(String value) => _joinedAt = value;

  // fromFirestore: tạo GroupMemberModel từ Firestore document data
  static GroupMemberModel fromFirestore(Map<String, dynamic> data) {
    return GroupMemberModel.full(
      userId: data['userId'] ?? '',
      groupId: data['groupId'] ?? '',
      role: data['role'] ?? 'member',
      joinedAt: data['joinedAt']?.toString() ?? '',
    );
  }

  // toFirestore: chuyển thành Map để ghi lên Firestore
  Map<String, dynamic> toFirestore() => {
    'userId': _userId,
    'groupId': _groupId,
    'role': _role,
    'joinedAt': _joinedAt,
  };

  // @override toString(): hiển thị thông tin quan hệ để debug
  @override
  String toString() =>
      'GroupMemberModel(userId: $_userId, groupId: $_groupId, role: $_role)';
}
