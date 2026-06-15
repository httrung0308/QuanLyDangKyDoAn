import 'package:cloud_firestore/cloud_firestore.dart';

/* MessageModel: class đại diện cho một tin nhắn trong chat nhóm.
   Mỗi tin nhắn có người gửi, nội dung, loại (văn bản/ảnh/file)
   và có thể bị đánh dấu là đã xoá (_isDeleted). */
class MessageModel {
  // Private fields
  String _id;
  String _groupId; // Tin nhắn thuộc nhóm chat nào
  String _senderId; // ID người gửi (tham chiếu UserModel)
  // Lưu sẵn tên người gửi để hiển thị nhanh, không cần query lại.
  String _senderName;
  String _senderAvatarUrl; // Lưu sẵn avatar URL để hiển thị nhanh
  String _content; // Nội dung tin nhắn (văn bản, URL ảnh, hoặc URL file)
  String _type; // 'text' | 'image' | 'file'
  String _attachmentName;
  String _attachmentFileType;
  int _attachmentSize;
  String _documentId;
  // Thời điểm gửi (chuỗi ISO 8601, ví dụ: '2025-02-10T08:00:00')
  String _createdAt;
  bool _isDeleted; // true nếu tin nhắn đã bị xoá (soft delete — vẫn giữ record)
  DateTime? _editedAt; // Thời điểm chỉnh sửa (nullable)

  // Default constructor: tin nhắn rỗng, type mặc định 'text'
  MessageModel()
    : _id = '',
      _groupId = '',
      _senderId = '',
      _senderName = '',
      _senderAvatarUrl = '',
      _content = '',
      _type = 'text',
      _attachmentName = '',
      _attachmentFileType = '',
      _attachmentSize = 0,
      _documentId = '',
      _createdAt = '',
      _isDeleted = false,
      _editedAt = null;

  /* Named constructor .full(): tạo tin nhắn với đầy đủ thông tin.
     senderId, senderName và content đều bắt buộc (required)
     vì tin nhắn không có 3 thứ này thì vô nghĩa. */
  MessageModel.full({
    required String id,
    required String groupId,
    required String senderId,
    required String senderName,
    required String content,
    String senderAvatarUrl = '',
    String type = 'text',
    String attachmentName = '',
    String attachmentFileType = '',
    int attachmentSize = 0,
    String documentId = '',
    String createdAt = '',
    bool isDeleted = false,
    DateTime? editedAt,
  }) : _id = id,
       _groupId = groupId,
       _senderId = senderId,
       _senderName = senderName,
       _senderAvatarUrl = senderAvatarUrl,
       _content = content,
       _type = type,
       _attachmentName = attachmentName,
       _attachmentFileType = attachmentFileType,
       _attachmentSize = attachmentSize,
       _documentId = documentId,
       _createdAt = createdAt,
       _isDeleted = isDeleted,
       _editedAt = editedAt;

  // Getters: cung cấp quyền đọc các field
  String get id => _id;
  String get groupId => _groupId;
  String get senderId => _senderId;
  String get senderName => _senderName;
  String get senderAvatarUrl => _senderAvatarUrl;
  String get content => _content;
  String get type => _type;
  String get attachmentName => _attachmentName;
  String get attachmentFileType => _attachmentFileType;
  int get attachmentSize => _attachmentSize;
  String get documentId => _documentId;
  String get createdAt => _createdAt;
  bool get isDeleted => _isDeleted;
  DateTime? get editedAt => _editedAt;

  /* Computed getters: xác định loại tin nhắn để render UI phù hợp.
     isText → hiển thị Text widget
     isImage → hiển thị Image widget
     isFile → hiển thị File download button */
  bool get isText => _type == 'text';
  bool get isImage => _type == 'image';
  bool get isFile => _type == 'file';
  bool get isEdited => _editedAt != null;
  bool get hasAttachment => isImage || isFile;
  String get attachmentDisplayName =>
      _attachmentName.isNotEmpty ? _attachmentName : _content;

  // Setter content: cho phép chỉnh sửa nội dung tin nhắn
  set content(String value) => _content = value;
  // Setter isDeleted: đánh dấu tin nhắn đã bị xoá (soft delete)
  set isDeleted(bool value) => _isDeleted = value;

  set type(String value) {
    // Chỉ chấp nhận 3 loại tin nhắn hợp lệ
    if (['text', 'image', 'file'].contains(value)) _type = value;
  }

  // copyWith: tạo bản sao với các field được thay đổi (dùng cho edit)
  MessageModel copyWith({
    String? id,
    String? groupId,
    String? senderId,
    String? senderName,
    String? senderAvatarUrl,
    String? content,
    String? type,
    String? attachmentName,
    String? attachmentFileType,
    int? attachmentSize,
    String? documentId,
    String? createdAt,
    bool? isDeleted,
    DateTime? editedAt,
  }) {
    return MessageModel.full(
      id: id ?? _id,
      groupId: groupId ?? _groupId,
      senderId: senderId ?? _senderId,
      senderName: senderName ?? _senderName,
      senderAvatarUrl: senderAvatarUrl ?? _senderAvatarUrl,
      content: content ?? _content,
      type: type ?? _type,
      attachmentName: attachmentName ?? _attachmentName,
      attachmentFileType: attachmentFileType ?? _attachmentFileType,
      attachmentSize: attachmentSize ?? _attachmentSize,
      documentId: documentId ?? _documentId,
      createdAt: createdAt ?? _createdAt,
      isDeleted: isDeleted ?? _isDeleted,
      editedAt: editedAt ?? _editedAt,
    );
  }

  // fromFirestore: tạo MessageModel từ Firestore document data
  static MessageModel fromFirestore(Map<String, dynamic> data, String id) {
    String createdAtStr = '';
    final createdAtVal = data['createdAt'];
    if (createdAtVal is Timestamp) {
      // Convert Firestore Timestamp → DateTime → ISO 8601 string
      createdAtStr = createdAtVal.toDate().toIso8601String();
    } else if (createdAtVal is String) {
      createdAtStr = createdAtVal;
    }

    return MessageModel.full(
      id: id,
      groupId: data['groupId'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      senderAvatarUrl: data['senderAvatarUrl'] ?? '',
      content: data['content'] ?? '',
      type: data['type'] ?? 'text',
      attachmentName: data['attachmentName'] ?? '',
      attachmentFileType: data['attachmentFileType'] ?? '',
      attachmentSize: (data['attachmentSize'] as num?)?.toInt() ?? 0,
      documentId: data['documentId']?.toString() ?? '',
      createdAt: createdAtStr,
      isDeleted: data['isDeleted'] ?? false,
      editedAt: data['editedAt'] != null
          ? (data['editedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // toFirestore: chuyển MessageModel thành Map để ghi lên Firestore
  Map<String, dynamic> toFirestore() => {
    'groupId': _groupId,
    'senderId': _senderId,
    'senderName': _senderName,
    'senderAvatarUrl': _senderAvatarUrl,
    'content': _content,
    'type': _type,
    if (_attachmentName.isNotEmpty) 'attachmentName': _attachmentName,
    if (_attachmentFileType.isNotEmpty)
      'attachmentFileType': _attachmentFileType,
    if (_attachmentSize > 0) 'attachmentSize': _attachmentSize,
    if (_documentId.isNotEmpty) 'documentId': _documentId,
    'isDeleted': _isDeleted,
    if (_editedAt != null) 'editedAt': Timestamp.fromDate(_editedAt!),
  };

  // @override toString(): tóm tắt tin nhắn để debug
  @override
  String toString() =>
      'MessageModel(id: $_id, senderId: $_senderId, type: $_type, createdAt: $_createdAt)';
}
