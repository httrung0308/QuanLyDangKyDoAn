import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/api/paging.dart';
import '../models/registration_model.dart';

class RegistrationService {
  RegistrationService._();
  static final RegistrationService instance = RegistrationService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _registrations = 'registrations';

  // ─── Runtime methods (REST default; Firestore legacy below for optional paths) ─

  Future<List<RegistrationModel>> getAllRegistrations() async {
    throw UnsupportedError(
      'REST registration listing requires a courseId. Use getPendingRegistrationsByCourse instead.',
    );
  }

  Future<List<RegistrationModel>> getPendingRegistrationsByCourse(
    String courseId,
  ) async {
    final page = await getPendingRegistrationsByCourseRest(courseId, size: 100);
    return page.content;
  }

  Future<RegistrationModel?> getActiveRegistrationForGroup(
    String groupId,
  ) async {
    final all = await getRegistrationsForGroup(groupId);
    try {
      return all.firstWhere((r) => r.isPending || r.isApproved);
    } catch (_) {
      return null;
    }
  }

  Future<bool> groupHasRegistrationInCourse(
    String groupId,
    String courseId,
  ) async {
    final all = await getRegistrationsForGroup(groupId);
    return all.any(
      (r) => r.courseId == courseId && (r.isPending || r.isApproved),
    );
  }

  Future<List<RegistrationModel>> getRegistrationsByTopic(String topicId) {
    throw UnsupportedError(
      'REST registration listing by topic is not exposed by the backend.',
    );
  }

  Future<List<RegistrationModel>> getRegistrationsForGroup(
    String groupId,
  ) async {
    final page = await getRegistrationsForGroupRest(groupId, size: 100);
    return page.content;
  }

  Future<String> submitRegistration(RegistrationModel reg) =>
      submitRegistrationRest(reg);

  Future<void> registerForTopic(RegistrationModel reg, bool isCustom) async {
    await submitRegistrationRest(reg);
  }

  Future<void> approveRegistration(
    String id,
    String lecturerId,
    String topicId,
  ) => approveRegistrationRest(id);

  Future<void> rejectRegistration(
    String id,
    String lecturerId,
    String reason,
  ) => rejectRegistrationRest(id, reason);

  Future<void> cancelRegistration(String id) => cancelRegistrationRest(id);

  // ─── Firestore legacy methods (quarantine; not demo runtime) ───────

  Future<List<RegistrationModel>> getAllRegistrationsFromFirestore() async {
    final snapshot = await _db
        .collection(_registrations)
        .orderBy('submittedAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => RegistrationModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<RegistrationModel?> getActiveRegistrationForGroupFromFirestore(
    String groupId,
  ) async {
    final all = await getRegistrationsForGroupFromFirestore(groupId);
    try {
      return all.firstWhere((r) => r.isPending || r.isApproved);
    } catch (_) {
      return null;
    }
  }

  Future<bool> groupHasRegistrationInCourseFromFirestore(
    String groupId,
    String courseId,
  ) async {
    final all = await getRegistrationsForGroupFromFirestore(groupId);
    return all.any(
      (r) => r.courseId == courseId && (r.isPending || r.isApproved),
    );
  }

  Future<List<RegistrationModel>> getRegistrationsByTopicFromFirestore(
    String topicId,
  ) async {
    final snapshot = await _db
        .collection(_registrations)
        .where('topicId', isEqualTo: topicId)
        .get();
    return snapshot.docs
        .map((doc) => RegistrationModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<List<RegistrationModel>> getRegistrationsForGroupFromFirestore(
    String groupId,
  ) async {
    final snapshot = await _db
        .collection(_registrations)
        .where('groupId', isEqualTo: groupId)
        .get();
    final sortedDocs = snapshot.docs.toList()
      ..sort((a, b) {
        final ta = a.data()['submittedAt'];
        final tb = b.data()['submittedAt'];
        if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta);
        return 0;
      });
    return sortedDocs
        .map((doc) => RegistrationModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<String> submitRegistrationInFirestore(RegistrationModel reg) async {
    final data = reg.toFirestore();
    data['submittedAt'] = FieldValue.serverTimestamp();
    final ref = await _db.collection(_registrations).add(data);
    return ref.id;
  }

  Future<void> registerForTopicInFirestore(
    RegistrationModel reg,
    bool isCustom,
  ) async {
    if (!isCustom) {
      await _db.runTransaction((txn) async {
        if (reg.topicId.isNotEmpty) {
          final topicRef = _db.collection('topics').doc(reg.topicId);
          final topicSnap = await txn.get(topicRef);
          final currentGroups =
              (topicSnap.data()?['currentGroups'] as num?)?.toInt() ?? 0;
          final maxGroups =
              (topicSnap.data()?['maxGroups'] as num?)?.toInt() ?? 0;

          if (maxGroups > 0 && currentGroups >= maxGroups) {
            throw Exception('Đề tài đã hết chỗ.');
          }

          txn.update(topicRef, {'currentGroups': FieldValue.increment(1)});
        }

        final data = reg.toFirestore();
        data['status'] = 'approved';
        data['submittedAt'] = FieldValue.serverTimestamp();
        data['reviewedAt'] = FieldValue.serverTimestamp();
        txn.set(_db.collection(_registrations).doc(), data);
      });
    } else {
      await submitRegistrationInFirestore(reg);
    }
  }

  Future<void> approveRegistrationInFirestore(
    String id,
    String lecturerId,
    String topicId,
  ) async {
    await _db.runTransaction((txn) async {
      final regRef = _db.collection(_registrations).doc(id);
      final regSnap = await txn.get(regRef);

      if (regSnap.data()?['status'] != 'pending') {
        throw Exception('Đơn đăng ký không còn ở trạng thái chờ duyệt.');
      }

      if (topicId.isNotEmpty) {
        final topicRef = _db.collection('topics').doc(topicId);
        final topicSnap = await txn.get(topicRef);
        final currentGroups =
            (topicSnap.data()?['currentGroups'] as num?)?.toInt() ?? 0;
        final maxGroups =
            (topicSnap.data()?['maxGroups'] as num?)?.toInt() ?? 0;

        if (maxGroups > 0 && currentGroups >= maxGroups) {
          throw Exception('Đề tài đã hết chỗ, không thể duyệt thêm nhóm.');
        }

        txn.update(topicRef, {'currentGroups': FieldValue.increment(1)});
      }

      txn.update(regRef, {
        'status': 'approved',
        'reviewedBy': lecturerId,
        'reviewedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> rejectRegistrationInFirestore(
    String id,
    String lecturerId,
    String reason,
  ) async {
    await _db.collection(_registrations).doc(id).update({
      'status': 'rejected',
      'reviewedBy': lecturerId,
      'rejectionReason': reason,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> cancelRegistrationInFirestore(String id) async {
    await _db.runTransaction((txn) async {
      final ref = _db.collection(_registrations).doc(id);
      final snap = await txn.get(ref);
      if (snap.data()?['status'] != 'pending') {
        throw Exception('Chỉ có thể hủy đơn đang chờ duyệt.');
      }
      txn.update(ref, {'status': 'cancelled'});
    });
  }

  // ─── REST methods ─────────────────────────────────────────────────

  Future<PageResponse<RegistrationModel>> getAllRegistrationsRest({
    int page = 0,
    int size = 20,
  }) async {
    throw UnsupportedError(
      'REST registration listing requires a courseId. Use getPendingRegistrationsByCourseRest instead.',
    );
  }

  Future<PageResponse<RegistrationModel>> getPendingRegistrationsByCourseRest(
    String courseId, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.registrations,
      queryParameters: {'courseId': courseId},
    );
    final list = (response.data['data'] as List? ?? [])
        .map((e) => _fromJson(e as Map<String, dynamic>))
        .toList();
    return PageResponse<RegistrationModel>(
      content: list,
      page: page,
      size: size,
      totalElements: list.length,
      totalPages: list.isEmpty ? 0 : 1,
    );
  }

  Future<PageResponse<RegistrationModel>> getRegistrationsForGroupRest(
    String groupId, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.registrationsByGroup(groupId),
    );
    final list = (response.data['data'] as List? ?? [])
        .map((e) => _fromJson(e as Map<String, dynamic>))
        .toList();
    return PageResponse<RegistrationModel>(
      content: list,
      page: page,
      size: size,
      totalElements: list.length,
      totalPages: list.isEmpty ? 0 : 1,
    );
  }

  Future<String> submitRegistrationRest(RegistrationModel reg) async {
    final response = await ApiClient.instance.post(
      ApiEndpoints.registrations,
      data: _toJson(reg),
    );
    return (response.data['data'])['id'].toString();
  }

  Future<void> approveRegistrationRest(String registrationId) async {
    await ApiClient.instance.patch(
      ApiEndpoints.registrationApprove(registrationId),
    );
  }

  Future<void> rejectRegistrationRest(
    String registrationId,
    String reason,
  ) async {
    await ApiClient.instance.patch(
      ApiEndpoints.registrationReject(registrationId),
      data: {'reason': reason},
    );
  }

  Future<void> cancelRegistrationRest(String registrationId) async {
    await ApiClient.instance.patch(
      ApiEndpoints.registrationCancel(registrationId),
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────────

  RegistrationModel _fromJson(Map<String, dynamic> data) {
    return RegistrationModel.full(
      id: data['id']?.toString() ?? '',
      groupId: data['groupId'] ?? '',
      topicId: data['topicId'] ?? '',
      courseId: data['courseId'] ?? '',
      groupName: data['groupName'] ?? '',
      topicTitle: data['topicTitle'] ?? '',
      status: data['status'] ?? 'pending',
      description: data['description'] ?? '',
      rejectionReason: data['rejectionReason'] ?? '',
      reviewedBy: data['reviewedBy'] ?? '',
      submittedAt: _parseDate(data['submittedAt']),
      reviewedAt: _parseDate(data['reviewedAt']),
    );
  }

  Map<String, dynamic> _toJson(RegistrationModel reg) => {
    'groupId': reg.groupId,
    'topicId': reg.topicId,
  };

  String _parseDate(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is DateTime) return value.toIso8601String();
    return '';
  }
}
