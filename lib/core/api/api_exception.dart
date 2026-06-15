class AppException implements Exception {
  final String code;
  final String message;
  final int? statusCode;

  AppException({required this.code, required this.message, this.statusCode});

  factory AppException.fromResponse(Map<String, dynamic> data, [int? status]) {
    return AppException(
      code: data['code'] ?? 'UNKNOWN',
      message: data['message'] ?? '',
      statusCode: status,
    );
  }

  factory AppException.network() =>
      AppException(code: 'NETWORK_ERROR', message: 'Mất kết nối mạng');

  String userMessage() {
    return switch (code) {
      'TOPIC_FULL' => 'Đề tài đã đủ nhóm đăng ký',
      'ALREADY_IN_GROUP_OF_COURSE' => 'Bạn đã thuộc nhóm khác trong môn này',
      'GROUP_INVITE_CODE_INVALID' => 'Mã mời không tồn tại',
      'MSSV_ALREADY_EXISTS' => 'MSSV đã được đăng ký',
      'EMAIL_ALREADY_EXISTS' => 'Email đã được sử dụng',
      'ROLE_CONFLICT' => 'Tài khoản đã có vai trò khác',
      'USER_NOT_FOUND' => 'Không tìm thấy người dùng',
      'TOPIC_NOT_FOUND' => 'Không tìm thấy đề tài',
      'COURSE_NOT_FOUND' => 'Không tìm thấy môn học',
      'GROUP_NOT_FOUND' => 'Không tìm thấy nhóm',
      'REGISTRATION_NOT_FOUND' => 'Không tìm thấy đơn đăng ký',
      'REGISTRATION_ALREADY_EXISTS' => 'Nhóm đã có đề tài trong môn học này',
      'UNAUTHORIZED' => 'Bạn không có quyền thực hiện thao tác này',
      'FORBIDDEN' => 'Truy cập bị từ chối',
      'NOT_IN_GROUP' => 'Bạn chưa thuộc nhóm nào trong môn học này',
      'ALREADY_LEADER' => 'Bạn đã là trưởng nhóm rồi',
      'CANNOT_LEAVE_GROUP' => 'Trưởng nhóm không thể rời nhóm',
      'INVALID_REQUEST' => 'Yêu cầu không hợp lệ',
      'NETWORK_ERROR' => 'Mất kết nối mạng, vui lòng thử lại',
      _ => message.isNotEmpty ? message : 'Có lỗi xảy ra',
    };
  }

  @override
  String toString() => 'AppException($code): $message';
}
