import 'package:dio/dio.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';

class CreatedLecturerAccount {
  final String uid;
  final String email;
  final String tempPassword;

  CreatedLecturerAccount({
    required this.uid,
    required this.email,
    required this.tempPassword,
  });
}

class AdminService {
  AdminService._();
  static final AdminService instance = AdminService._();

  // ─── REST methods ─────────────────────────────────────────────────

  Future<CreatedLecturerAccount> createLecturerAccount({
    required String email,
    required String name,
    required String faculty,
    String phone = '',
  }) async {
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.adminCreateLecturer,
        data: {
          'email': email,
          'fullName': name,
          'faculty': faculty,
          'phone': phone,
        },
      );
      final data = response.data['data'] as Map<String, dynamic>;
      return CreatedLecturerAccount(
        uid: data['uid']?.toString() ?? '',
        email: data['email']?.toString() ?? email,
        tempPassword: data['tempPassword']?.toString() ?? '',
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map) {
        throw Exception((data['message'] as String?) ?? 'Có lỗi xảy ra.');
      }
      throw Exception('Có lỗi xảy ra.');
    }
  }

  Future<void> uploadStudentList(
    String courseId,
    String filePath,
    String fileName,
  ) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });
      await ApiClient.instance.postFormData(
        ApiEndpoints.adminUploadStudents(courseId),
        formData,
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map) {
        throw Exception((data['message'] as String?) ?? 'Có lỗi xảy ra.');
      }
      throw Exception('Có lỗi xảy ra.');
    }
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.adminDashboardStats(),
    );
    return response.data['data'];
  }

  Future<void> disableUser(String userId, bool disable) async {
    await ApiClient.instance.patch(
      disable
          ? ApiEndpoints.adminDisableUser(userId)
          : ApiEndpoints.adminEnableUser(userId),
    );
  }
}
