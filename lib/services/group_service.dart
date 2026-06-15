import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/api/paging.dart';
import '../models/group_model.dart';
import '../models/user_model.dart';

class GroupService {
  GroupService._();
  static final GroupService instance = GroupService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _groups = 'groups';

  // ─── Runtime methods (REST default; Firestore legacy below for optional paths) ─

  Future<List<GroupModel>> getGroupsForUser(String userId) async {
    final page = await getGroupsForUserRest(userId, size: 100);
    final groups = await Future.wait(
      page.content.map((group) async {
        final detail = await getGroupByIdRest(group.id);
        return detail ?? group;
      }),
    );
    groups.sort((a, b) => a.name.compareTo(b.name));
    return groups;
  }

  Future<GroupModel?> getGroupById(String groupId) => getGroupByIdRest(groupId);

  Future<String> createGroup(GroupModel group) => createGroupRest(group);

  Future<void> removeMember(String groupId, String userId) =>
      removeMemberRest(groupId, userId);

  Future<void> leaveGroup(String groupId) => leaveGroupRest(groupId);

  Future<void> transferLeadership(String groupId, String newLeaderId) =>
      transferLeadershipRest(groupId, newLeaderId);

  Future<void> dissolveGroup(String groupId) => dissolveGroupRest(groupId);

  Future<GroupModel?> joinByInviteCode(String code) =>
      joinByInviteCodeRest(code);

  Future<void> updateGroup(GroupModel group) {
    return updateGroupRest(group);
  }

  Future<void> updateName(String groupId, String newName) {
    return updateNameRest(groupId, newName);
  }

  Future<List<GroupModel>> getGroupsByCourseId(String courseId) {
    return getGroupsByCourseRest(courseId).then((page) => page.content);
  }

  Future<List<GroupModel>> getOpenGroups() {
    return getOpenGroupsRest().then((page) => page.content);
  }

  Future<GroupModel?> findByInviteCode(String code) {
    return findByInviteCodeRest(code);
  }

  Future<void> addMember(String groupId, String userId) {
    throw UnsupportedError(
      'REST arbitrary add-member is not exposed by the backend. Use join by invite code or join requests.',
    );
  }

  // ─── Firestore legacy methods (quarantine; not demo runtime) ───────

  Future<List<GroupModel>> getGroupsForUserFromFirestore(String userId) async {
    final snapshot = await _db
        .collection(_groups)
        .where('memberIds', arrayContains: userId)
        .get();
    return snapshot.docs
        .map((doc) => GroupModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<List<GroupModel>> getGroupsByCourseIdFromFirestore(
    String courseId,
  ) async {
    final snapshot = await _db
        .collection(_groups)
        .where('courseId', isEqualTo: courseId)
        .get();
    return snapshot.docs
        .map((doc) => GroupModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<GroupModel?> getGroupByIdFromFirestore(String groupId) async {
    final doc = await _db.collection(_groups).doc(groupId).get();
    if (!doc.exists || doc.data() == null) return null;
    return GroupModel.fromFirestore(doc.data()!, doc.id);
  }

  Future<List<GroupModel>> getOpenGroupsFromFirestore() async {
    final snapshot = await _db
        .collection(_groups)
        .where('status', isEqualTo: 'forming')
        .get();
    return snapshot.docs
        .map((doc) => GroupModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<GroupModel?> findByInviteCodeFromFirestore(String code) async {
    final snapshot = await _db
        .collection(_groups)
        .where('inviteCode', isEqualTo: code.toUpperCase())
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return GroupModel.fromFirestore(doc.data(), doc.id);
  }

  Future<String> createGroupInFirestore(GroupModel group) async {
    final data = group.toFirestore();
    data['inviteCode'] = _generateInviteCode();
    data['createdAt'] = FieldValue.serverTimestamp();
    final ref = await _db.collection(_groups).add(data);
    return ref.id;
  }

  Future<void> updateGroupInFirestore(GroupModel group) async {
    await _db.collection(_groups).doc(group.id).update(group.toFirestore());
  }

  Future<void> addMemberInFirestore(String groupId, String userId) async {
    await _db.collection(_groups).doc(groupId).update({
      'memberIds': FieldValue.arrayUnion([userId]),
    });
  }

  Future<void> removeMemberInFirestore(String groupId, String userId) async {
    await _db.collection(_groups).doc(groupId).update({
      'memberIds': FieldValue.arrayRemove([userId]),
    });
  }

  Future<void> transferLeadershipInFirestore(
    String groupId,
    String newLeaderId,
  ) async {
    await _db.collection(_groups).doc(groupId).update({
      'leaderId': newLeaderId,
    });
  }

  Future<void> dissolveGroupInFirestore(String groupId) async {
    await _db.collection(_groups).doc(groupId).delete();
  }

  Future<void> updateNameInFirestore(String groupId, String newName) async {
    await _db.collection(_groups).doc(groupId).update({'name': newName});
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rand = Random();
    return List.generate(8, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  // ─── REST methods ─────────────────────────────────────────────────

  Future<PageResponse<GroupModel>> getGroupsForUserRest(
    String userId, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(ApiEndpoints.userMeGroups());
    final list = (response.data['data'] as List? ?? [])
        .map((e) => _fromJson(e as Map<String, dynamic>))
        .toList();
    return PageResponse<GroupModel>(
      content: list,
      page: page,
      size: size,
      totalElements: list.length,
      totalPages: list.isEmpty ? 0 : 1,
    );
  }

  Future<PageResponse<GroupModel>> getGroupsByCourseRest(
    String courseId, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.courseGroups(courseId),
    );
    final list = (response.data['data'] as List? ?? [])
        .map((e) => _fromJson(e as Map<String, dynamic>))
        .toList();
    return PageResponse<GroupModel>(
      content: list,
      page: page,
      size: size,
      totalElements: list.length,
      totalPages: list.isEmpty ? 0 : 1,
    );
  }

  Future<GroupModel?> getGroupByIdRest(String groupId) async {
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.groupById(groupId),
      );
      return _fromJson(response.data['data']);
    } catch (_) {
      return null;
    }
  }

  Future<GroupModel?> joinByInviteCodeRest(String code) async {
    final response = await ApiClient.instance.post(
      ApiEndpoints.groupJoin(),
      data: {'inviteCode': code.trim().toUpperCase()},
    );
    return _fromJson(response.data['data']);
  }

  Future<String> createGroupRest(GroupModel group) async {
    final response = await ApiClient.instance.post(
      ApiEndpoints.groups,
      data: _toJson(group),
    );
    return (response.data['data'])['id'].toString();
  }

  Future<void> updateGroupRest(GroupModel group) async {
    await ApiClient.instance.patch(
      ApiEndpoints.groupById(group.id),
      data: {'name': group.name},
    );
  }

  Future<void> updateNameRest(String groupId, String newName) async {
    await ApiClient.instance.patch(
      ApiEndpoints.groupById(groupId),
      data: {'name': newName.trim()},
    );
  }

  Future<void> dissolveGroupRest(String groupId) async {
    await ApiClient.instance.delete(ApiEndpoints.groupById(groupId));
  }

  Future<void> addMemberRest(String groupId, String userId) async {
    throw UnsupportedError(
      'REST arbitrary add-member is not exposed by the backend. Use join by invite code or join requests.',
    );
  }

  Future<PageResponse<GroupModel>> getOpenGroupsRest({
    String? courseId,
    int page = 0,
    int size = 20,
  }) async {
    if (courseId == null || courseId.isEmpty) {
      return PageResponse<GroupModel>(
        content: const [],
        page: page,
        size: size,
        totalElements: 0,
        totalPages: 0,
      );
    }
    final response = await ApiClient.instance.get(
      ApiEndpoints.courseOpenGroups(courseId),
    );
    final list = (response.data['data'] as List? ?? [])
        .map((e) => _fromJson(e as Map<String, dynamic>))
        .toList();
    return PageResponse<GroupModel>(
      content: list,
      page: page,
      size: size,
      totalElements: list.length,
      totalPages: list.isEmpty ? 0 : 1,
    );
  }

  Future<GroupModel?> findByInviteCodeRest(String code) async {
    final normalizedCode = code.trim().toUpperCase();
    if (normalizedCode.isEmpty) return null;
    final response = await ApiClient.instance.get(
      ApiEndpoints.groupInvitePreview(normalizedCode),
    );
    return _fromJson(response.data['data']);
  }

  Future<void> removeMemberRest(String groupId, String userId) async {
    await ApiClient.instance.delete(
      '${ApiEndpoints.groupMembers(groupId)}/$userId',
    );
  }

  Future<void> leaveGroupRest(String groupId) async {
    await ApiClient.instance.post(ApiEndpoints.groupLeave(groupId));
  }

  Future<void> transferLeadershipRest(
    String groupId,
    String newLeaderId,
  ) async {
    await ApiClient.instance.post(
      ApiEndpoints.groupTransferLeader(groupId),
      data: {'newLeaderId': newLeaderId},
    );
  }

  GroupModel _fromJson(Map<String, dynamic> data) {
    final memberData = data['members'] is List ? data['members'] as List : null;
    final memberIds = memberData != null
        ? memberData
              .map((e) => (e as Map<String, dynamic>)['userId']?.toString())
              .whereType<String>()
              .toList()
        : List<String>.from(data['memberIds'] ?? []);
    final memberSummaries = memberData == null
        ? <UserModel>[]
        : memberData
              .map((e) {
                final member = e as Map<String, dynamic>;
                return UserModel.student(
                  id: member['userId']?.toString() ?? '',
                  email: '',
                  displayName: member['displayName'] ?? '',
                  avatarUrl: member['avatarUrl'] ?? '',
                );
              })
              .where((user) => user.id.isNotEmpty)
              .toList();
    return GroupModel.full(
      id: data['id']?.toString() ?? '',
      name: data['name'] ?? '',
      courseId: data['courseId'] ?? '',
      leaderId: data['leaderId'] ?? '',
      memberIds: memberIds,
      memberSummaries: memberSummaries,
      memberCount: (data['memberCount'] as num?)?.toInt(),
      inviteCode: data['inviteCode'] ?? '',
      status: data['status'] ?? 'forming',
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> _toJson(GroupModel group) => {
    'name': group.name,
    'courseId': group.courseId,
  };

  String _parseDate(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is DateTime) return value.toIso8601String();
    return '';
  }
}
