import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../models/join_request_model.dart';
import '../../models/user_model.dart';
import '../../services/group_service.dart';
import '../../services/join_request_service.dart';
import '../../services/user_service.dart';
import '../../providers/group_provider.dart';
import '../common/member_tile_widget.dart';
import '../common/user_avatar_widget.dart';
import 'group_invite_sheet.dart';

// GroupMembersTab: tab thành viên nhóm + yêu cầu xin vào (leader only)
class GroupMembersTab extends StatefulWidget {
  final GroupModel group;
  final String currentUserId;

  const GroupMembersTab({
    super.key,
    required this.group,
    required this.currentUserId,
  });

  @override
  State<GroupMembersTab> createState() => _GroupMembersTabState();
}

class _GroupMembersTabState extends State<GroupMembersTab> {
  List<UserModel> _members = [];
  bool _loading = true;

  bool get _isLeader => widget.group.leaderId == widget.currentUserId;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  void _showInviteSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => GroupInviteSheet(group: widget.group),
    );
  }

  Future<void> _loadMembers() async {
    try {
      final members = widget.group.memberSummaries.isNotEmpty
          ? widget.group.memberSummaries
          : await UserService.instance.getUsersByIds(widget.group.memberIds);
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

  void _confirmKick(UserModel user) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa thành viên'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Xóa "${user.displayName}" khỏi nhóm?'),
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
                        widget.group.id,
                        user.id,
                      );
                      setState(
                        () => _members.removeWhere((u) => u.id == user.id),
                      );
                      if (mounted) {
                        context.read<GroupProvider>().reload(
                          widget.currentUserId,
                        );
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
                          widget.group.id,
                          user.id,
                        );
                        if (!mounted) return;
                        await context.read<GroupProvider>().reload(
                          widget.currentUserId,
                        );
                        if (!mounted) return;
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Đã chuyển quyền cho ${user.displayName}',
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
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        // Yêu cầu xin vào nhóm — chỉ leader thấy
        if (_isLeader)
          _PendingJoinRequestsSection(
            group: widget.group,
            onMemberAccepted: _loadMembers,
          ),
        Expanded(
          child: ListView.separated(
            itemCount: _members.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
            itemBuilder: (_, i) {
              final user = _members[i];
              return MemberTileWidget(
                user: user,
                isLeader: user.id == widget.group.leaderId,
                isCurrentUser: user.id == widget.currentUserId,
                currentUserIsLeader: _isLeader,
                onKick: () => _confirmKick(user),
                onTransfer: () => _confirmTransfer(user),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            onPressed: () => _showInviteSheet(context),
            icon: const Icon(Icons.person_add_outlined),
            label: const Text('Mời thành viên'),
          ),
        ),
      ],
    );
  }
}

// _PendingJoinRequestsSection: danh sách yêu cầu xin vào nhóm chờ duyệt
// Chỉ hiển thị cho leader — ẩn nếu không có request nào
class _PendingJoinRequestsSection extends StatefulWidget {
  final GroupModel group;
  final VoidCallback
  onMemberAccepted; // gọi khi chấp nhận xong để reload members

  const _PendingJoinRequestsSection({
    required this.group,
    required this.onMemberAccepted,
  });

  @override
  State<_PendingJoinRequestsSection> createState() =>
      _PendingJoinRequestsSectionState();
}

class _PendingJoinRequestsSectionState
    extends State<_PendingJoinRequestsSection> {
  List<JoinRequestModel> _requests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    // addPostFrameCallback: đảm bảo widget đã build xong trước khi setState
    // Tránh lỗi "setState called during build" khi _PendingJoinRequestsSection
    // được chèn vào cây widget trong quá trình rebuild của GroupMembersTab
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final list = await JoinRequestService.instance.getPendingRequestsForGroup(
        widget.group.id,
      );
      if (mounted) {
        setState(() {
          _requests = list;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _accept(JoinRequestModel req) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await JoinRequestService.instance.acceptRequest(req);
      if (!mounted) return;
      setState(() => _requests.removeWhere((r) => r.id == req.id));
      widget.onMemberAccepted(); // reload members list in parent
      messenger.showSnackBar(
        SnackBar(content: Text('Đã chấp nhận ${req.userName} vào nhóm.')),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showRejectDialog(JoinRequestModel req) {
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Từ chối ${req.userName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Yêu cầu này sẽ được đánh dấu là đã từ chối.'),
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
                      try {
                        await JoinRequestService.instance.rejectRequest(req.id);
                        if (mounted) {
                          setState(
                            () => _requests.removeWhere((r) => r.id == req.id),
                          );
                        }
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Đã từ chối yêu cầu.')),
                        );
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              e.toString().replaceFirst('Exception: ', ''),
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text('Từ chối'),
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
    if (_loading || _requests.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            children: [
              const Icon(Icons.inbox_outlined, size: 18, color: Colors.orange),
              const SizedBox(width: 6),
              Text(
                'Yêu cầu xin vào nhóm (${_requests.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              TextButton(onPressed: _load, child: const Text('Làm mới')),
            ],
          ),
        ),
        ..._requests.map(
          (req) => _JoinRequestCard(
            request: req,
            onAccept: () => _accept(req),
            onReject: () => _showRejectDialog(req),
          ),
        ),
        const Divider(),
      ],
    );
  }
}

// _JoinRequestCard: card hiển thị một yêu cầu xin vào nhóm
class _JoinRequestCard extends StatelessWidget {
  final JoinRequestModel request;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _JoinRequestCard({
    required this.request,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  UserAvatarWidget(displayName: request.userName, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.userName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (request.createdAt.isNotEmpty)
                          Text(
                            request.createdAt,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (request.message.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    request.message,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: const Text('Từ chối'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onAccept,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Chấp nhận'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
