import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/join_request_model.dart';

class JoinRequestService {
  JoinRequestService._();
  static final JoinRequestService instance = JoinRequestService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _col = 'joinRequests';
  static const String _groups = 'groups';

  String _docId(String groupId, String userId) => '${groupId}_$userId';

  Future<String> submitRequest(JoinRequestModel req) async {
    return submitRequestRest(req);
  }

  Future<void> acceptRequest(JoinRequestModel req) async {
    await acceptRequestRest(req.id);
  }

  Future<void> rejectRequest(String id, {String feedback = ''}) async {
    await rejectRequestRest(id);
  }

  Future<List<JoinRequestModel>> getPendingRequestsForGroup(String groupId) {
    return getPendingRequestsForGroupRest(groupId);
  }

  // Backend does not expose user pending-request lookup; browse flow is hidden.
  Future<Map<String, JoinRequestModel>> getUserPendingRequests(
    String userId,
  ) async {
    return {};
  }

  Future<JoinRequestModel?> getUserRequestForGroup(
    String groupId,
    String userId,
  ) {
    throw UnsupportedError(
      'REST user join-request lookup is not exposed by the backend.',
    );
  }

  // ─── Firestore methods (legacy only) ───────────────────────────────

  Future<String> submitRequestInFirestore(JoinRequestModel req) async {
    final docId = _docId(req.groupId, req.userId);
    final ref = _db.collection(_col).doc(docId);
    await _db.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (snap.exists) {
        final status = snap.data()?['status'];
        if (status == 'pending' || status == 'accepted') {
          throw Exception(
            'Bạn đã có yêu cầu đang chờ hoặc đã được duyệt cho nhóm này.',
          );
        }
      }
      final data = req.toFirestore();
      data['createdAt'] = FieldValue.serverTimestamp();
      txn.set(ref, data);
    });
    return docId;
  }

  Future<void> acceptRequestInFirestore(JoinRequestModel req) async {
    final reqRef = _db.collection(_col).doc(req.id);
    final groupRef = _db.collection(_groups).doc(req.groupId);

    await _db.runTransaction((txn) async {
      final reqSnap = await txn.get(reqRef);
      final groupSnap = await txn.get(groupRef);

      if (reqSnap.data()?['status'] != 'pending') {
        throw Exception('Yêu cầu này không còn ở trạng thái chờ.');
      }
      if (groupSnap.data()?['status'] != 'forming') {
        throw Exception(
          'Nhóm đã đóng tuyển hoặc không còn ở trạng thái tuyển thành viên.',
        );
      }

      txn.update(reqRef, {
        'status': 'accepted',
        'respondedAt': FieldValue.serverTimestamp(),
      });
      txn.update(groupRef, {
        'memberIds': FieldValue.arrayUnion([req.userId]),
      });
    });
  }

  Future<void> rejectRequestInFirestore(
    String id, {
    String feedback = '',
  }) async {
    final ref = _db.collection(_col).doc(id);
    await _db.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (snap.data()?['status'] != 'pending') {
        throw Exception('Yêu cầu này không còn ở trạng thái chờ.');
      }
      txn.update(ref, {
        'status': 'rejected',
        'feedback': feedback,
        'respondedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<List<JoinRequestModel>> getPendingRequestsForGroupFromFirestore(
    String groupId,
  ) async {
    final snapshot = await _db
        .collection(_col)
        .where('groupId', isEqualTo: groupId)
        .where('status', isEqualTo: 'pending')
        .get();
    return snapshot.docs
        .map((doc) => JoinRequestModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<Map<String, JoinRequestModel>> getUserPendingRequestsFromFirestore(
    String userId,
  ) async {
    final snapshot = await _db
        .collection(_col)
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .get();
    return {
      for (final doc in snapshot.docs)
        doc.data()['groupId'] as String: JoinRequestModel.fromFirestore(
          doc.data(),
          doc.id,
        ),
    };
  }

  Future<JoinRequestModel?> getUserRequestForGroupFromFirestore(
    String groupId,
    String userId,
  ) async {
    final ref = _db.collection(_col).doc(_docId(groupId, userId));
    final snap = await ref.get();
    if (!snap.exists) return null;
    return JoinRequestModel.fromFirestore(snap.data()!, snap.id);
  }

  // ─── REST methods ─────────────────────────────────────────────────

  Future<String> submitRequestRest(JoinRequestModel req) async {
    final response = await ApiClient.instance.post(
      ApiEndpoints.joinRequestsByGroup(req.groupId),
    );
    final data = response.data['data'] as Map<String, dynamic>;
    return data['id']?.toString() ?? '';
  }

  Future<List<JoinRequestModel>> getPendingRequestsForGroupRest(
    String groupId, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.joinRequestsByGroup(groupId),
    );
    final data = response.data['data'] as List? ?? [];
    return data
        .map((e) => JoinRequestModel.fromRestJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> acceptRequestRest(String requestId) async {
    await ApiClient.instance.patch(ApiEndpoints.joinRequestApprove(requestId));
  }

  Future<void> rejectRequestRest(String requestId) async {
    await ApiClient.instance.patch(ApiEndpoints.joinRequestReject(requestId));
  }
}
