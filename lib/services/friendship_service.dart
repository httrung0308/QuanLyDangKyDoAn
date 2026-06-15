import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/api/paging.dart';
import '../models/friendship_model.dart';
import '../models/user_model.dart';
import 'user_service.dart';

class FriendshipService {
  FriendshipService._();
  static final FriendshipService instance = FriendshipService._();

  Future<String> sendFriendRequest(String receiverId) async {
    final response = await ApiClient.instance.post(
      ApiEndpoints.friendships,
      data: {'receiverId': receiverId},
    );
    return (response.data['data'])['id'].toString();
  }

  Future<void> acceptFriendRequest(String friendshipId) async {
    await ApiClient.instance.patch(ApiEndpoints.friendshipAccept(friendshipId));
  }

  Future<void> declineFriendRequest(String friendshipId) async {
    await ApiClient.instance.patch(ApiEndpoints.friendshipReject(friendshipId));
  }

  Future<void> cancelFriendRequest(String friendshipId) async {
    await ApiClient.instance.delete(ApiEndpoints.friendshipById(friendshipId));
  }

  Future<void> removeFriend(String friendshipId) async {
    await ApiClient.instance.delete(ApiEndpoints.friendshipById(friendshipId));
  }

  Future<List<FriendshipModel>> getFriendsRest(String userId) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.friendships,
      queryParameters: {'status': 'accepted'},
    );
    return _friendshipListFromResponse(response.data);
  }

  Future<List<FriendshipModel>> getPendingRequestsRest(String userId) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.friendshipPending(),
    );
    return _friendshipListFromResponse(response.data);
  }

  Future<List<FriendshipModel>> getSentRequestsRest(String userId) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.friendshipSent(),
    );
    return _friendshipListFromResponse(response.data);
  }

  Future<PageResponse<UserModel>> searchUsersRest(
    String query, {
    int page = 0,
    int size = 20,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return PageResponse<UserModel>(
        content: const [],
        page: 0,
        size: 0,
        totalElements: 0,
        totalPages: 0,
      );
    }
    final response = await ApiClient.instance.get(
      ApiEndpoints.usersFriendSearch(),
      queryParameters: {'q': trimmed, 'page': page, 'size': size},
    );
    return PageResponse.fromJson(
      response.data['data'],
      (e) => _userFromJson(e as Map<String, dynamic>),
    );
  }

  Future<List<UserModel>> searchUsers(String query) async {
    return (await searchUsersRest(query)).content;
  }

  Future<bool> areFriends(String userId1, String userId2) async {
    final friendships = await getFriendsRest(userId1);
    return friendships.any(
      (f) =>
          (f.senderId == userId1 && f.receiverId == userId2) ||
          (f.senderId == userId2 && f.receiverId == userId1),
    );
  }

  Future<bool> hasPendingRequest(String senderId, String receiverId) async {
    final pending = [
      ...await getPendingRequestsRest(receiverId),
      ...await getSentRequestsRest(senderId),
    ];
    return pending.any(
      (f) => f.senderId == senderId && f.receiverId == receiverId,
    );
  }

  Future<UserModel?> getUserById(String userId) {
    return UserService.instance.getUser(userId);
  }

  List<FriendshipModel> _friendshipListFromResponse(
    Map<String, dynamic> responseData,
  ) {
    final data = responseData['data'] as List? ?? [];
    return data.map((e) => _fromJson(e as Map<String, dynamic>)).toList();
  }

  FriendshipModel _fromJson(Map<String, dynamic> data) {
    return FriendshipModel.full(
      id: data['id']?.toString() ?? '',
      senderId: data['senderId'] ?? '',
      receiverId: data['receiverId'] ?? '',
      status: _statusFromString(data['status']),
      createdAt: _parseDateTime(data['createdAt']),
      updatedAt: _parseDateTime(data['updatedAt'] ?? data['acceptedAt']),
      otherUser: data['otherUser'] is Map<String, dynamic>
          ? _userFromJson(data['otherUser'] as Map<String, dynamic>)
          : null,
    );
  }

  UserModel _userFromJson(Map<String, dynamic> data) {
    final role = (data['role'] as String? ?? 'student').toLowerCase();
    final displayName =
        data['displayName'] as String? ?? data['name'] as String? ?? '';
    final id = data['id']?.toString() ?? data['uid']?.toString() ?? '';
    switch (role) {
      case 'lecturer':
        return UserModel.lecturer(
          id: id,
          email: data['email'] ?? '',
          displayName: displayName,
          phone: data['phone'] ?? '',
          avatarUrl: data['avatarUrl'] ?? '',
          isActive: data['isActive'] ?? true,
          mustChangePassword: data['mustChangePassword'] ?? false,
        );
      case 'admin':
        return UserModel.admin(
          id: id,
          email: data['email'] ?? '',
          displayName: displayName,
          phone: data['phone'] ?? '',
          avatarUrl: data['avatarUrl'] ?? '',
          mustChangePassword: data['mustChangePassword'] ?? false,
        );
      default:
        return UserModel.student(
          id: id,
          email: data['email'] ?? '',
          displayName: displayName,
          phone: data['phone'] ?? '',
          avatarUrl: data['avatarUrl'] ?? '',
          isActive: data['isActive'] ?? true,
          mustChangePassword: data['mustChangePassword'] ?? false,
          mssv: data['mssv'] ?? '',
          dateOfBirth: data['dateOfBirth'] ?? '',
          faculty: data['faculty'] ?? '',
          className: data['className'] ?? '',
          academicYear: data['academicYear'] ?? '',
        );
    }
  }

  FriendshipStatus _statusFromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'accepted':
        return FriendshipStatus.accepted;
      case 'declined':
      case 'rejected':
        return FriendshipStatus.declined;
      default:
        return FriendshipStatus.pending;
    }
  }

  DateTime _parseDateTime(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
