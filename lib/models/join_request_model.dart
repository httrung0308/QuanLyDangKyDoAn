import '../utils/date_formatter.dart';

/* JoinRequestModel: đại diện cho yêu cầu xin gia nhập nhóm của một sinh viên.
   Vòng đời: pending → approved/accepted / rejected. */
class JoinRequestModel {
  final String id;
  final String groupId;
  final String groupName; // denormalized để hiển thị nhanh
  final String userId;
  final String userName; // denormalized để leader thấy tên ngay
  final String status; // 'pending' | 'approved'/'accepted' | 'rejected'
  final String message; // lời giới thiệu từ sinh viên (tùy chọn)
  final String feedback; // phản hồi từ leader khi từ chối
  final String createdAt; // thời điểm gửi yêu cầu (formatted)
  final String respondedAt; // thời điểm leader phản hồi (formatted)

  JoinRequestModel({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.userId,
    required this.userName,
    this.status = 'pending',
    this.message = '',
    this.feedback = '',
    this.createdAt = '',
    this.respondedAt = '',
  });

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted' || status == 'approved';
  bool get isRejected => status == 'rejected';

  // fromFirestore: tạo model từ Firestore document
  static JoinRequestModel fromFirestore(Map<String, dynamic> data, String id) {
    return JoinRequestModel(
      id: id,
      groupId: data['groupId'] ?? '',
      groupName: data['groupName'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      status: data['status'] ?? 'pending',
      message: data['message'] ?? '',
      feedback: data['feedback'] ?? '',
      createdAt: formatTimestamp(data['createdAt']),
      respondedAt: formatTimestamp(data['respondedAt']),
    );
  }

  static JoinRequestModel fromRestJson(Map<String, dynamic> data) {
    return JoinRequestModel(
      id: data['id']?.toString() ?? '',
      groupId: data['groupId'] ?? '',
      groupName: data['groupName'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? data['displayName'] ?? '',
      status: data['status'] ?? 'pending',
      message: data['message'] ?? '',
      feedback: data['feedback'] ?? '',
      createdAt: _parseRestDate(data['createdAt'] ?? data['requestedAt']),
      respondedAt: _parseRestDate(data['respondedAt']),
    );
  }

  // toFirestore: chuyển thành Map để ghi lên Firestore.
  // createdAt/respondedAt KHÔNG có ở đây — dùng server timestamp trong service.
  Map<String, dynamic> toFirestore() => {
    'groupId': groupId,
    'groupName': groupName,
    'userId': userId,
    'userName': userName,
    'status': status,
    'message': message,
    'feedback': feedback,
  };

  static String _parseRestDate(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is DateTime) return value.toIso8601String();
    return '';
  }
}
