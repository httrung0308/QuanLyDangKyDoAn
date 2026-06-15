import 'package:flutter/widgets.dart';
import '../models/group_model.dart';
import '../services/group_service.dart';
import '../services/cache_storage_service.dart';

// GroupProvider: quản lý trạng thái danh sách nhóm của user hiện tại
class GroupProvider extends ChangeNotifier {
  List<GroupModel> _myGroups = [];
  List<GroupModel> _openGroups = [];
  bool _isLoading = false;
  String? _error;

  List<GroupModel> get myGroups => List.unmodifiable(_myGroups);
  List<GroupModel> get openGroups => List.unmodifiable(_openGroups);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // loadMyGroups: tải từ cache trước, rồi REST backend
  Future<void> loadMyGroups(String userId) async {
    if (userId.isEmpty) return;
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    try {
      // Try cache first for fast display
      final cached = await CacheStorageService.instance.getCachedGroups();
      if (cached.isNotEmpty) {
        _myGroups = cached
            .where((g) => g.hasMember(userId) || g.leaderId == userId)
            .toList();
        WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
      }
      // Then fetch fresh from REST backend
      _myGroups = await GroupService.instance.getGroupsForUser(userId);
      await CacheStorageService.instance.cacheGroups(_myGroups);
    } catch (e) {
      _error = 'Không thể tải danh sách nhóm';
    }
    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // sync: pull-to-refresh - fetch fresh data from REST backend
  Future<void> sync(String userId) async {
    try {
      _myGroups = await GroupService.instance.getGroupsForUser(userId);
      await CacheStorageService.instance.cacheGroups(_myGroups);
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    } catch (e) {
      debugPrint('[GroupProvider] sync error: $e');
    }
  }

  // reload: tải lại danh sách nhóm (dùng cho pull-to-refresh)
  Future<void> reload(String userId) => loadMyGroups(userId);

  Future<void> loadOpenGroups({String? courseId}) async {
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    try {
      _openGroups = await GroupService.instance
          .getOpenGroupsRest(courseId: courseId)
          .then((page) => page.content);
    } catch (e) {
      _error = 'Không thể tải danh sách nhóm đang tuyển';
    }
    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // joinByCode: tham gia nhóm theo mã mời qua REST backend
  Future<GroupModel?> joinByCode(String code, String userId) async {
    final group = await GroupService.instance.joinByInviteCode(code);
    await loadMyGroups(userId);
    return group;
  }

  // createGroup: tạo nhóm mới, trả về ID và thêm vào state
  Future<String> createGroup(GroupModel group) async {
    final id = await GroupService.instance.createGroup(group);
    await loadMyGroups(group.leaderId);
    return id;
  }

  // addMember: backend không hỗ trợ thêm tùy ý; dùng joinByCode/join request.
  Future<void> addMember(String groupId, String userId) =>
      GroupService.instance.addMember(groupId, userId);

  // removeMember: xóa thành viên khỏi nhóm qua REST backend
  Future<void> removeMember(String groupId, String userId) =>
      GroupService.instance.removeMember(groupId, userId);

  // transferLeadership: chuyển quyền trưởng nhóm qua REST backend
  Future<void> transferLeadership(String groupId, String newLeaderId) =>
      GroupService.instance.transferLeadership(groupId, newLeaderId);

  // dissolveGroup: giải tán nhóm, xóa khỏi state local
  Future<void> dissolveGroup(String groupId) async {
    await GroupService.instance.dissolveGroup(groupId);
    _myGroups.removeWhere((g) => g.id == groupId);
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  Future<void> updateName(String groupId, String newName) async {
    await GroupService.instance.updateName(groupId, newName);
    final index = _myGroups.indexWhere((g) => g.id == groupId);
    if (index != -1) {
      final current = _myGroups[index];
      _myGroups[index] = GroupModel.full(
        id: current.id,
        name: newName.trim(),
        courseId: current.courseId,
        leaderId: current.leaderId,
        memberIds: current.memberIds,
        memberSummaries: current.memberSummaries,
        memberCount: current.memberCount,
        inviteCode: current.inviteCode,
        status: current.status,
        createdAt: current.createdAt,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    }
  }
}
