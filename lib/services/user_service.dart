import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import '../core/api/api_exception.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/api/paging.dart';
import '../models/user_model.dart';

class RegisterPayload {
  final String mssv;
  final String displayName;
  final String? dateOfBirth;
  final String? faculty;
  final String? className;
  final String? academicYear;
  final String? phone;
  final String? avatarUrl;
  final String? idToken;

  RegisterPayload({
    required this.mssv,
    required this.displayName,
    this.dateOfBirth,
    this.faculty,
    this.className,
    this.academicYear,
    this.phone,
    this.avatarUrl,
    this.idToken,
  });

  Map<String, dynamic> toJson() => {
    'mssv': mssv,
    'displayName': displayName,
    if (dateOfBirth != null) 'dob': _toIsoDate(dateOfBirth!),
    if (faculty != null) 'faculty': faculty,
    if (className != null) 'className': className,
    if (academicYear != null) 'academicYear': academicYear,
    if (phone != null) 'phone': phone,
    if (avatarUrl != null) 'avatarUrl': avatarUrl,
    if (idToken != null) 'idToken': idToken,
  };

  String _toIsoDate(String value) {
    final trimmed = value.trim();
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(trimmed)) return trimmed;
    final parts = trimmed.split('/');
    if (parts.length == 3) {
      return '${parts[2].padLeft(4, '0')}-'
          '${parts[1].padLeft(2, '0')}-'
          '${parts[0].padLeft(2, '0')}';
    }
    return trimmed;
  }
}

class UserService {
  UserService._();
  static final UserService instance = UserService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _col = 'users';

  // REST methods (use ApiClient.instance internally)

  Future<UserModel?> getMe() async {
    try {
      final response = await ApiClient.instance.get(ApiEndpoints.userMe);
      final data = response.data['data'];
      if (data == null) return null;
      return _fromJson(data);
    } on DioException catch (error) {
      final appError = error.error;
      if (appError is AppException && appError.code == 'USER_NOT_FOUND') {
        return null;
      }
      rethrow;
    }
  }

  Future<UserModel> register(RegisterPayload payload) async {
    final response = await ApiClient.instance.post(
      ApiEndpoints.userRegister(),
      data: payload.toJson(),
    );
    final data = response.data['data'];
    return _fromJson(data);
  }

  Future<void> updateMe(Map<String, dynamic> updates) async {
    await ApiClient.instance.patch(ApiEndpoints.userMe, data: updates);
  }

  Future<void> updateCurrentUser(UserModel user) async {
    await updateMe({
      'displayName': user.displayName,
      'phone': user.phone,
      'avatarUrl': user.avatarUrl,
      'faculty': user.faculty,
      'className': user.className,
      'academicYear': user.academicYear,
    });
  }

  Future<void> updateFcmToken(String token) async {
    await ApiClient.instance.post(
      ApiEndpoints.userFcmToken(),
      data: {'fcmToken': token},
    );
  }

  Future<UserModel> markPasswordChanged() async {
    final response = await ApiClient.instance.post(
      ApiEndpoints.userPasswordChanged(),
    );
    return _fromJson(response.data['data']);
  }

  Future<PageResponse<UserModel>> listByRole({
    String? role,
    String? search,
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.usersSearch(),
      queryParameters: {
        if (role != null && role.isNotEmpty) 'role': role,
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'size': size,
      },
    );
    return PageResponse.fromJson(
      response.data['data'],
      (e) => _fromJson(e as Map<String, dynamic>),
    );
  }

  // ─── Firestore methods (kept for backward compatibility) ─────────────

  Future<void> createUser(UserModel user) async {
    final data = user.toFirestore();
    data['createdAt'] = FieldValue.serverTimestamp();
    await _db.collection(_col).doc(user.id).set(data);
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db
        .collection(_col)
        .doc(uid)
        .get()
        .timeout(const Duration(seconds: 8));
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromFirestore(doc.data()!, doc.id);
  }

  Future<void> updateUser(UserModel user) async {
    await _db.collection(_col).doc(user.id).update(user.toFirestore());
  }

  Future<List<UserModel>> getUsersByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.userSummaries(),
        queryParameters: {'ids': ids.join(',')},
      );
      final data = Map<String, dynamic>.from(response.data['data'] ?? {});
      return ids
          .map((id) => data[id])
          .whereType<Map<String, dynamic>>()
          .map(_fromJson)
          .toList();
    } catch (_) {
      final snapshots = await Future.wait(
        ids.map((id) => _db.collection(_col).doc(id).get()),
      );
      return snapshots
          .where((doc) => doc.exists && doc.data() != null)
          .map((doc) => UserModel.fromFirestore(doc.data()!, doc.id))
          .toList();
    }
  }

  Future<bool> userExists(String uid) async {
    final doc = await _db.collection(_col).doc(uid).get();
    return doc.exists;
  }

  Future<bool> emailExists(String email) async {
    final snap = await _db
        .collection(_col)
        .where('email', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  Future<List<UserModel>> getUsersByClassName(
    String className, {
    List<String> excludeIds = const [],
  }) async {
    if (className.isEmpty) return [];
    final snap = await _db
        .collection(_col)
        .where('className', isEqualTo: className)
        .get();
    return snap.docs
        .where((doc) => !excludeIds.contains(doc.id))
        .map((doc) => UserModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<Map<String, String>> getUserNamesByIds(List<String> ids) async {
    if (ids.isEmpty) return {};
    final response = await ApiClient.instance.get(
      ApiEndpoints.userSummaries(),
      queryParameters: {'ids': ids.join(',')},
    );
    final data = Map<String, dynamic>.from(response.data['data'] ?? {});
    return {
      for (final entry in data.entries)
        entry.key: (entry.value['displayName']?.toString().isNotEmpty ?? false)
            ? entry.value['displayName'].toString()
            : entry.value['email']?.toString() ?? '',
    };
  }

  // ─── Helper ─────────────────────────────────────────────────────────

  UserModel fromJson(Map<String, dynamic> data) => _fromJson(data);

  UserModel _fromJson(Map<String, dynamic> data) {
    final role = (data['role'] as String? ?? 'student').toLowerCase();
    final displayName =
        data['displayName'] as String? ?? data['name'] as String? ?? '';
    switch (role) {
      case 'lecturer':
        return UserModel.lecturer(
          id: data['id']?.toString() ?? data['uid']?.toString() ?? '',
          email: data['email'] ?? '',
          displayName: displayName,
          phone: data['phone'] ?? '',
          avatarUrl: data['avatarUrl'] ?? '',
          faculty: data['faculty'] ?? '',
          isActive: data['isActive'] ?? true,
          mustChangePassword: data['mustChangePassword'] ?? false,
        );
      case 'admin':
        return UserModel.admin(
          id: data['id']?.toString() ?? data['uid']?.toString() ?? '',
          email: data['email'] ?? '',
          displayName: displayName,
          phone: data['phone'] ?? '',
          avatarUrl: data['avatarUrl'] ?? '',
          faculty: data['faculty'] ?? '',
          isActive: data['isActive'] ?? true,
          mustChangePassword: data['mustChangePassword'] ?? false,
        );
      default:
        return UserModel.student(
          id: data['id']?.toString() ?? data['uid']?.toString() ?? '',
          email: data['email'] ?? '',
          displayName: displayName,
          phone: data['phone'] ?? '',
          avatarUrl: data['avatarUrl'] ?? '',
          isActive: data['isActive'] ?? true,
          mustChangePassword: data['mustChangePassword'] ?? false,
          mssv: data['mssv'] ?? '',
          dateOfBirth: data['dob']?.toString() ?? data['dateOfBirth'] ?? '',
          faculty: data['faculty'] ?? '',
          className: data['className'] ?? '',
          academicYear: data['academicYear'] ?? '',
        );
    }
  }

  static String errorMessage(dynamic error) {
    final appError = error is AppException ? error : null;
    return appError?.userMessage() ?? 'Không thể tải dữ liệu người dùng';
  }
}
