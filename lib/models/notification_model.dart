import 'package:cloud_firestore/cloud_firestore.dart';

/* NotificationModel: class đại diện cho một thông báo gửi đến người dùng.
   Hệ thống gửi thông báo khi có sự kiện: được mời vào nhóm, đơn đăng ký
   được duyệt, có nhiệm vụ mới, tin nhắn mới, hoặc thông báo hệ thống. */
class NotificationModel {
  // Private fields
  String _id;
  String _userId;       // ID người nhận thông báo
  String _title;        // Tiêu đề ngắn gọn (hiển thị in đậm trên màn hình)
  String _body;         // Nội dung chi tiết thông báo
  // Loại thông báo — dùng để quyết định icon và điều hướng khi nhấn
  String _type;         // 'group_invite' | 'registration' | 'task' | 'system' | 'chat'
  String _referenceId;  // ID của đối tượng liên quan (groupId, registrationId, taskId, ...)
  bool _isRead;         // false = chưa đọc (hiển thị badge đỏ), true = đã đọc
  String _createdAt;    // Thời điểm tạo thông báo

  // Default constructor: thông báo rỗng, chưa đọc, loại 'system'
  NotificationModel()
    : _id = '',
      _userId = '',
      _title = '',
      _body = '',
      _type = 'system',
      _referenceId = '',
      _isRead = false,
      _createdAt = '';

  /* Named constructor .full(): tạo thông báo đầy đủ thông tin.
     id, userId, title và body là bắt buộc — đây là thông tin tối thiểu
     cần có để hiển thị một thông báo có nghĩa cho người dùng. */
  NotificationModel.full({
    required String id,
    required String userId,
    required String title,
    required String body,
    String type = 'system',
    String referenceId = '',
    bool isRead = false,
    String createdAt = '',
  }) : _id = id,
       _userId = userId,
       _title = title,
       _body = body,
       _type = type,
       _referenceId = referenceId,
       _isRead = isRead,
       _createdAt = createdAt;

  // Getters: quyền đọc từng field
  String get id => _id;
  String get userId => _userId;
  String get title => _title;
  String get body => _body;
  String get type => _type;
  String get referenceId => _referenceId;
  bool get isRead => _isRead;
  String get createdAt => _createdAt;

  // Computed getter: đảo ngược isRead — tiện dùng khi đếm thông báo chưa đọc
  bool get isUnread => !_isRead;

  // Setter isRead: đánh dấu thông báo đã đọc/chưa đọc
  set isRead(bool value) => _isRead = value;

  set title(String value) {
    // Tiêu đề không được để rỗng
    if (value.isNotEmpty) _title = value;
  }

  // Setter body: cập nhật nội dung thông báo
  set body(String value) => _body = value;

  set type(String value) {
    // const: tạo List hằng số tại compile time — hiệu quả hơn List thường
    const valid = ['group_invite', 'registration', 'task', 'system', 'chat'];
    if (valid.contains(value)) _type = value;
  }

  /* Method markAsRead(): đánh dấu thông báo đã đọc.
     Là method riêng thay vì dùng setter để code đọc rõ ý nghĩa hơn.
     Gọi: notification.markAsRead() thay vì notification.isRead = true. */
  void markAsRead() => _isRead = true;

  // copyWith: create a new NotificationModel with updated fields (immutable update)
  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    String? type,
    String? referenceId,
    bool? isRead,
    String? createdAt,
  }) {
    return NotificationModel.full(
      id: id ?? _id,
      userId: userId ?? _userId,
      title: title ?? _title,
      body: body ?? _body,
      type: type ?? _type,
      referenceId: referenceId ?? _referenceId,
      isRead: isRead ?? _isRead,
      createdAt: createdAt ?? _createdAt,
    );
  }

  // Helper: convert Firestore Timestamp to dd/MM/yyyy HH:mm format
  static String _formatTimestamp(dynamic value) {
    if (value == null) return '';
    DateTime date;
    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    } else {
      return value.toString();
    }
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  // fromFirestore: tạo NotificationModel từ Firestore document
  static NotificationModel fromFirestore(Map<String, dynamic> data, String id) {
    return NotificationModel.full(
      id: id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      type: data['type'] ?? 'system',
      referenceId: data['referenceId'] ?? '',
      isRead: data['isRead'] ?? false,
      createdAt: _formatTimestamp(data['createdAt']),
    );
  }

  // @override toString(): tóm tắt thông báo để debug
  @override
  String toString() =>
      'NotificationModel(id: $_id, userId: $_userId, type: $_type, isRead: $_isRead)';
}
