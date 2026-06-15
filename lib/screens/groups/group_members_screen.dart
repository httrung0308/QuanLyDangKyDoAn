import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../providers/group_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/group_service.dart';
import '../../services/user_service.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/member_tile_widget.dart';

// GroupMembersScreen: màn hình quản lý thành viên nhóm từ REST group detail.
class GroupMembersScreen extends StatefulWidget {
  final GroupModel? group;

  const GroupMembersScreen({super.key, this.group});

  @override
  State<GroupMembersScreen> createState() => _GroupMembersScreenState();
}

class _GroupMembersScreenState extends State<GroupMembersScreen> {
  List<UserModel> _members = [];
  bool _loading = true;
  int _maxSize = AppConstants.maxGroupSize;

  GroupModel get _group => widget.group!;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final members = _group.memberSummaries.isNotEmpty
          ? _group.memberSummaries
          : await UserService.instance.getUsersByIds(_group.memberIds);
      // Lấy maxGroupSize từ CourseProvider (cache local)
      if (mounted) {
        setState(() {
          _members = members;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String get _currentUserId =>
      context.read<UserProvider>().currentUser?.id ?? '';

  bool get _isLeader => _group.leaderId == _currentUserId;

  void _confirmKick(UserModel user) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa thành viên'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bạn muốn xóa "${user.displayName}" khỏi nhóm?'),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Hủy'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await GroupService.instance.removeMember(
                        _group.id,
                        user.id,
                      );
                      setState(
                        () => _members.removeWhere((u) => u.id == user.id),
                      );
                      if (mounted) {
                        context.read<GroupProvider>().reload(_currentUserId);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Đã xóa ${user.displayName} khỏi nhóm',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('Xóa'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmTransfer(UserModel user) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chuyển quyền trưởng nhóm'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Chuyển quyền trưởng nhóm cho "${user.displayName}"?'),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Hủy'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final messenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);
                      try {
                        await GroupService.instance.transferLeadership(
                          _group.id,
                          user.id,
                        );
                        if (!mounted) return;
                        await context.read<GroupProvider>().reload(
                          _currentUserId,
                        );
                        if (!mounted) return;
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Đã chuyển quyền trưởng nhóm cho ${user.displayName}',
                            ),
                          ),
                        );
                        navigator.pop();
                      } catch (e) {
                        if (mounted) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Lỗi: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    child: const Text('Xác nhận'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.group == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy thông tin nhóm')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _loading ? 'Thành viên' : 'Thành viên (${_members.length}/$_maxSize)',
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: _members.length,
                    itemBuilder: (_, i) {
                      final user = _members[i];
                      final isLeader = user.id == _group.leaderId;
                      final isMe = user.id == _currentUserId;
                      return MemberTileWidget(
                        user: user,
                        isLeader: isLeader,
                        isCurrentUser: isMe,
                        currentUserIsLeader: _isLeader,
                        onKick: () => _confirmKick(user),
                        onTransfer: () => _confirmTransfer(user),
                      );
                    },
                  ),
                ),
                if (_members.length < _maxSize)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppConstants.routeGroupJoin,
                      ),
                      icon: const Icon(Icons.person_add_outlined),
                      label: const Text('Mời thành viên'),
                    ),
                  ),
              ],
            ),
    );
  }
}
