import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import '../core/api/paging.dart';
import '../models/friendship_model.dart';
import '../models/user_model.dart';
import '../services/friendship_service.dart';
import '../services/user_service.dart';

class FriendshipProvider extends ChangeNotifier {
  List<FriendshipModel> _friends = [];
  List<FriendshipModel> _pendingRequests = [];
  List<FriendshipModel> _sentRequests = [];
  List<UserModel> _searchResults = [];
  final Map<String, UserModel> _userCache = {};
  final Map<String, Future<UserModel?>> _userFutures = {};
  final Set<String> _pendingActions = {};
  String? _currentUserId;
  int _reloadGeneration = 0;
  int _searchGeneration = 0;
  String _searchQuery = '';
  int _searchPage = 0;
  bool _hasMoreSearchResults = false;
  bool _isLoading = false;
  bool _isSearching = false;
  String? _error;

  List<FriendshipModel> get friends => List.unmodifiable(_friends);
  List<FriendshipModel> get pendingRequests =>
      List.unmodifiable(_pendingRequests);
  List<FriendshipModel> get sentRequests => List.unmodifiable(_sentRequests);
  List<UserModel> get searchResults => List.unmodifiable(_searchResults);
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  bool get hasMoreSearchResults => _hasMoreSearchResults;
  String? get error => _error;
  bool isSendingTo(String userId) => _pendingActions.contains('send:$userId');
  bool isActingOn(String id) => _pendingActions.contains('friendship:$id');

  Future<void> initialize(String userId) async {
    if (userId.isEmpty) return;
    _currentUserId = userId;
    await reload();
  }

  Future<void> reload({bool rethrowOnError = false}) async {
    final userId = _currentUserId;
    if (userId == null || userId.isEmpty) return;
    final generation = ++_reloadGeneration;
    _setLoading(true);
    try {
      final results = await Future.wait([
        FriendshipService.instance.getFriendsRest(userId),
        FriendshipService.instance.getPendingRequestsRest(userId),
        FriendshipService.instance.getSentRequestsRest(userId),
      ]);
      if (generation != _reloadGeneration || userId != _currentUserId) {
        return;
      }
      _friends = results[0];
      _pendingRequests = results[1];
      _sentRequests = results[2];
      _cacheOtherUsers([..._friends, ..._pendingRequests, ..._sentRequests]);
      _error = null;
    } catch (_) {
      _error = 'Không thể tải dữ liệu bạn bè';
      if (rethrowOnError) rethrow;
    } finally {
      if (generation == _reloadGeneration && userId == _currentUserId) {
        _setLoading(false);
      }
    }
  }

  UserModel? getFriendUser(FriendshipModel friendship, String currentUserId) {
    final friendId = friendship.senderId == currentUserId
        ? friendship.receiverId
        : friendship.senderId;
    return _userCache[friendId] ?? friendship.otherUser;
  }

  UserModel? getRequestSenderUser(FriendshipModel request) {
    return _userCache[request.senderId] ?? request.otherUser;
  }

  UserModel? getRequestReceiverUser(FriendshipModel request) {
    return _userCache[request.receiverId] ?? request.otherUser;
  }

  Future<void> sendRequest(String receiverId) async {
    await _runAction(
      () => FriendshipService.instance.sendFriendRequest(receiverId),
      'Không thể gửi lời mời kết bạn',
      actionKey: 'send:$receiverId',
    );
  }

  Future<void> acceptRequest(String friendshipId) async {
    await _runAction(
      () => FriendshipService.instance.acceptFriendRequest(friendshipId),
      'Không thể chấp nhận lời mời',
      actionKey: 'friendship:$friendshipId',
    );
  }

  Future<void> declineRequest(String friendshipId) async {
    await _runAction(
      () => FriendshipService.instance.declineFriendRequest(friendshipId),
      'Không thể từ chối lời mời',
      actionKey: 'friendship:$friendshipId',
    );
  }

  Future<void> cancelRequest(String friendshipId) async {
    await _runAction(
      () => FriendshipService.instance.cancelFriendRequest(friendshipId),
      'Không thể hủy lời mời',
      actionKey: 'friendship:$friendshipId',
    );
  }

  Future<void> removeFriend(String friendshipId) async {
    await _runAction(
      () => FriendshipService.instance.removeFriend(friendshipId),
      'Không thể xóa bạn',
      actionKey: 'friendship:$friendshipId',
    );
  }

  Future<void> searchUsers(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      clearSearch();
      return;
    }
    final generation = ++_searchGeneration;
    _searchQuery = trimmed;
    _searchResults = [];
    _searchPage = 0;
    _hasMoreSearchResults = false;
    _isSearching = true;
    _error = null;
    _notify();
    try {
      await reload(rethrowOnError: true);
      if (generation != _searchGeneration) return;
      final page = await FriendshipService.instance.searchUsersRest(trimmed);
      if (generation != _searchGeneration) return;
      _applySearchPage(page);
    } catch (_) {
      if (generation != _searchGeneration) return;
      _error = 'Không thể tìm kiếm người dùng';
    } finally {
      if (generation == _searchGeneration) {
        _isSearching = false;
        _notify();
      }
    }
  }

  Future<void> loadMoreSearchResults() async {
    if (_searchQuery.isEmpty || !_hasMoreSearchResults || _isSearching) return;
    final generation = ++_searchGeneration;
    _isSearching = true;
    _notify();
    try {
      final page = await FriendshipService.instance.searchUsersRest(
        _searchQuery,
        page: _searchPage + 1,
      );
      if (generation != _searchGeneration) return;
      final existingIds = _searchResults.map((user) => user.id).toSet();
      _searchResults.addAll(
        page.content.where((user) => existingIds.add(user.id)),
      );
      _searchPage = page.page;
      _hasMoreSearchResults = page.hasMore;
    } catch (_) {
      if (generation != _searchGeneration) return;
      _error = 'Không thể tải thêm người dùng';
    } finally {
      if (generation == _searchGeneration) {
        _isSearching = false;
        _notify();
      }
    }
  }

  void clearSearch() {
    _searchGeneration++;
    _searchResults = [];
    _searchQuery = '';
    _searchPage = 0;
    _hasMoreSearchResults = false;
    _isSearching = false;
    _notify();
  }

  String friendshipStatusFor(String currentUserId, String otherUserId) {
    if (_friends.any((f) => _matchesPair(f, currentUserId, otherUserId))) {
      return 'friends';
    }
    if (_sentRequests.any(
      (f) => f.senderId == currentUserId && f.receiverId == otherUserId,
    )) {
      return 'pending_sent';
    }
    if (_pendingRequests.any(
      (f) => f.senderId == otherUserId && f.receiverId == currentUserId,
    )) {
      return 'pending_received';
    }
    return 'none';
  }

  FriendshipModel? sentRequestTo(String receiverId) {
    for (final request in _sentRequests) {
      if (request.receiverId == receiverId) return request;
    }
    return null;
  }

  void _applySearchPage(PageResponse<UserModel> page) {
    _searchResults = page.content;
    _searchPage = page.page;
    _hasMoreSearchResults = page.hasMore;
  }

  Future<UserModel?> getUserById(String userId) async {
    if (_userCache.containsKey(userId)) {
      return _userCache[userId];
    }
    return _userFutures.putIfAbsent(userId, () async {
      final user = await UserService.instance.getUser(userId);
      if (user != null) _userCache[userId] = user;
      _userFutures.remove(userId);
      return user;
    });
  }

  Future<void> _runAction(
    Future<dynamic> Function() action,
    String message, {
    required String actionKey,
  }) async {
    if (_pendingActions.contains(actionKey)) return;
    _pendingActions.add(actionKey);
    _setLoading(true);
    try {
      await action();
      await reload(rethrowOnError: true);
    } catch (_) {
      _error = message;
      rethrow;
    } finally {
      _pendingActions.remove(actionKey);
      _setLoading(false);
    }
  }

  void _cacheOtherUsers(List<FriendshipModel> friendships) {
    for (final friendship in friendships) {
      final otherUser = friendship.otherUser;
      if (otherUser != null) {
        _userCache[otherUser.id] = otherUser;
      }
    }
  }

  bool _matchesPair(FriendshipModel friendship, String a, String b) {
    return (friendship.senderId == a && friendship.receiverId == b) ||
        (friendship.senderId == b && friendship.receiverId == a);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) _error = null;
    _notify();
  }

  void _notify() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return;
    }
    notifyListeners();
  }
}
