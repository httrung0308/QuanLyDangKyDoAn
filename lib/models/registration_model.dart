import '../utils/date_formatter.dart';

/* RegistrationModel: class đại diện cho đơn đăng ký đề tài của một nhóm.
   Khi nhóm muốn đăng ký một đề tài cho một môn học, hệ thống tạo một
   RegistrationModel và gửi đến giảng viên để duyệt. Theo dõi toàn bộ
   vòng đời: pending → approved/rejected/cancelled. */
class RegistrationModel {
  // Private fields
  String _id;
  String _groupId; // Nhóm gửi đơn đăng ký
  String _topicId; // Đề tài muốn đăng ký
  String _courseId; // Môn học của đề tài
  String _groupName; // Tên nhóm (denormalized để hiển thị nhanh)
  String _topicTitle; // Tiêu đề đề tài (denormalized để hiển thị nhanh)
  String _status; // 'pending' | 'approved' | 'rejected' | 'cancelled'
  String _description; // Lý do/mô tả của nhóm khi gửi đơn
  String _rejectionReason; // Lý do giảng viên từ chối (nếu có)
  String _reviewedBy; // ID giảng viên đã duyệt đơn (lecturerId)
  String _submittedAt; // Thời điểm nhóm nộp đơn
  String _reviewedAt; // Thời điểm giảng viên duyệt đơn

  // Default constructor: đơn mới, trạng thái là 'pending' (chờ duyệt)
  RegistrationModel()
    : _id = '',
      _groupId = '',
      _topicId = '',
      _courseId = '',
      _groupName = '',
      _topicTitle = '',
      _status = 'pending',
      _description = '',
      _rejectionReason = '',
      _reviewedBy = '',
      _submittedAt = '',
      _reviewedAt = '';

  /* Named constructor .full(): tạo đơn đăng ký với đầy đủ thông tin.
     groupId, topicId và courseId là bắt buộc — đây là thông tin cốt lõi của đơn. */
  RegistrationModel.full({
    required String id,
    required String groupId,
    required String topicId,
    required String courseId,
    String groupName = '',
    String topicTitle = '',
    String status = 'pending',
    String description = '',
    String rejectionReason = '',
    String reviewedBy = '',
    String submittedAt = '',
    String reviewedAt = '',
  }) : _id = id,
       _groupId = groupId,
       _topicId = topicId,
       _courseId = courseId,
       _groupName = groupName,
       _topicTitle = topicTitle,
       _status = status,
       _description = description,
       _rejectionReason = rejectionReason,
       _reviewedBy = reviewedBy,
       _submittedAt = submittedAt,
       _reviewedAt = reviewedAt;

  // Getters: quyền đọc từng field
  String get id => _id;
  String get groupId => _groupId;
  String get topicId => _topicId;
  String get courseId => _courseId;
  String get groupName => _groupName;
  String get topicTitle => _topicTitle;
  String get status => _status;
  String get description => _description;
  String get rejectionReason => _rejectionReason;
  String get reviewedBy => _reviewedBy;
  String get submittedAt => _submittedAt;
  String get reviewedAt => _reviewedAt;
  String get submittedAtDisplay => _formatDisplayDate(_submittedAt);
  String get reviewedAtDisplay => _formatDisplayDate(_reviewedAt);

  /* Computed getters: kiểm tra trạng thái đơn đăng ký.
     Dùng trong UI để hiển thị badge màu phù hợp:
     - isPending → màu vàng (đang chờ)
     - isApproved → màu xanh lá (được duyệt)
     - isRejected → màu đỏ (bị từ chối)
     - isCancelled → màu xám (đã huỷ) */
  bool get isPending => _status == 'pending';
  bool get isApproved => _status == 'approved';
  bool get isRejected => _status == 'rejected';
  bool get isCancelled => _status == 'cancelled';

  // Setters đơn giản: giảng viên cập nhật sau khi duyệt
  set description(String value) => _description = value;
  set rejectionReason(String value) => _rejectionReason = value;
  set reviewedBy(String value) => _reviewedBy = value;
  set reviewedAt(String value) => _reviewedAt = value;

  set status(String value) {
    // Chỉ chấp nhận 4 trạng thái hợp lệ trong vòng đời đơn đăng ký
    if (['pending', 'approved', 'rejected', 'cancelled'].contains(value)) {
      _status = value;
    }
  }

  String _formatDisplayDate(String value) {
    if (value.isEmpty) return '';
    final formatted = formatTimestamp(value);
    return formatted.isNotEmpty ? formatted : value;
  }

  // fromFirestore: tạo RegistrationModel từ Firestore document data
  static RegistrationModel fromFirestore(Map<String, dynamic> data, String id) {
    return RegistrationModel.full(
      id: id,
      groupId: data['groupId'] ?? '',
      topicId: data['topicId'] ?? '',
      courseId: data['courseId'] ?? '',
      groupName: data['groupName'] ?? '',
      topicTitle: data['topicTitle'] ?? '',
      status: data['status'] ?? 'pending',
      description: data['description'] ?? '',
      rejectionReason: data['rejectionReason'] ?? '',
      reviewedBy: data['reviewedBy'] ?? '',
      submittedAt: formatTimestamp(data['submittedAt']),
      reviewedAt: formatTimestamp(data['reviewedAt']),
    );
  }

  // toFirestore: chuyển thành Map để ghi lên Firestore.
  // Không bao gồm submittedAt/reviewedAt — luôn được set bởi server timestamp trong service.
  Map<String, dynamic> toFirestore() => {
    'groupId': _groupId,
    'topicId': _topicId,
    'courseId': _courseId,
    'groupName': _groupName,
    'topicTitle': _topicTitle,
    'status': _status,
    'description': _description,
    'rejectionReason': _rejectionReason,
    'reviewedBy': _reviewedBy,
  };

  // @override toString(): thông tin tóm tắt để debug
  @override
  String toString() =>
      'RegistrationModel(id: $_id, groupId: $_groupId, topicId: $_topicId, status: $_status)';
}
