import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/topic_model.dart';
import '../../providers/topic_proposal_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/course_service.dart';
import '../../services/group_service.dart';
import '../../widgets/common/confirm_dialog_actions.dart';
import '../../widgets/common/loading_widget.dart';

// TopicProposalApprovalScreen: giảng viên duyệt đề tài đề xuất — 3 tab theo trạng thái
class TopicProposalApprovalScreen extends StatefulWidget {
  const TopicProposalApprovalScreen({super.key});

  @override
  State<TopicProposalApprovalScreen> createState() =>
      _TopicProposalApprovalScreenState();
}

class _TopicProposalApprovalScreenState
    extends State<TopicProposalApprovalScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Set<String> _loadingIds = {};

  // Map để lưu course name theo courseId
  Map<String, String> _courseNames = {};
  // Map để lưu group name theo groupId
  Map<String, String> _groupNames = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final lecturerId = context.read<UserProvider>().currentUser?.id ?? '';
      context.read<TopicProposalProvider>().load(lecturerId).then((_) {
        _loadRelatedNames();
      });
    });
  }

  Future<void> _loadRelatedNames() async {
    final provider = context.read<TopicProposalProvider>();
    final allTopics = [
      ...provider.pending,
      ...provider.approved,
      ...provider.rejected,
    ];

    final courseNames = <String, String>{};
    final groupNames = <String, String>{};

    for (final topic in allTopics) {
      if (topic.courseId.isNotEmpty &&
          !courseNames.containsKey(topic.courseId)) {
        final course = await CourseService.instance.getCourse(topic.courseId);
        if (course != null) {
          courseNames[topic.courseId] = course.name;
        }
      }
      if (topic.proposingGroupId.isNotEmpty &&
          topic.proposingGroupName.isEmpty &&
          !groupNames.containsKey(topic.proposingGroupId)) {
        final group = await GroupService.instance.getGroupById(
          topic.proposingGroupId,
        );
        if (group != null) {
          groupNames[topic.proposingGroupId] = group.name;
        }
      }
    }

    if (mounted) {
      setState(() {
        _courseNames = courseNames;
        _groupNames = groupNames;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TopicProposalProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return Scaffold(
            appBar: AppBar(title: const Text('Duyệt đề tài')),
            body: const LoadingWidget(),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Duyệt đề tài'),
            bottom: TabBar(
              controller: _tabController,
              tabs: [
                Tab(text: 'Chờ duyệt (${provider.pending.length})'),
                Tab(text: 'Đã duyệt (${provider.approved.length})'),
                Tab(text: 'Từ chối (${provider.rejected.length})'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildList(provider.pending, isPending: true),
              _buildList(provider.approved),
              _buildList(provider.rejected, isRejected: true),
            ],
          ),
        );
      },
    );
  }

  Widget _buildList(
    List<TopicModel> topics, {
    bool isPending = false,
    bool isRejected = false,
  }) {
    if (topics.isEmpty) {
      return Center(
        child: Text(
          isPending ? 'Không có đề tài nào chờ duyệt.' : 'Không có dữ liệu.',
          style: TextStyle(color: Colors.grey[600]),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        final lecturerId = context.read<UserProvider>().currentUser?.id ?? '';
        await context.read<TopicProposalProvider>().reload(lecturerId);
        await _loadRelatedNames();
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        itemCount: topics.length,
        itemBuilder: (context, index) => _buildCard(
          topics[index],
          isPending: isPending,
          isRejected: isRejected,
        ),
      ),
    );
  }

  Widget _buildCard(
    TopicModel topic, {
    bool isPending = false,
    bool isRejected = false,
  }) {
    final courseName = _courseNames[topic.courseId] ?? '';
    final groupName = topic.proposingGroupName.isNotEmpty
        ? topic.proposingGroupName
        : (_groupNames[topic.proposingGroupId] ?? 'Nhóm không tên');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Môn học
            if (courseName.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  courseName,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.blue[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    topic.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildStatusBadge(topic.status),
              ],
            ),
            const SizedBox(height: 6),
            if (topic.description.isNotEmpty)
              Text(
                topic.description,
                style: TextStyle(color: Colors.grey[700], fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 8),
            // Công nghệ - nền xám chữ đen
            if (topic.technologies.isNotEmpty)
              Wrap(
                spacing: 4,
                runSpacing: 2,
                children: topic.technologies
                    .take(4)
                    .map(
                      (t) => Chip(
                        label: Text(
                          t,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black87,
                          ),
                        ),
                        backgroundColor: Colors.grey[200],
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 4),
            Text(
              'Nhóm: $groupName',
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),

            // Nút Duyệt / Từ chối (tab Chờ duyệt)
            if (isPending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _loadingIds.contains(topic.id)
                          ? null
                          : () => _showRejectDialog(topic),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: _loadingIds.contains('${topic.id}_reject')
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Từ chối'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _loadingIds.contains(topic.id)
                          ? null
                          : () => _approve(topic),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: _loadingIds.contains(topic.id)
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Duyệt'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;
    switch (status) {
      case 'pending':
        color = Colors.orange;
        label = 'Chờ duyệt';
        break;
      case 'available':
        color = Colors.green;
        label = 'Đã duyệt';
        break;
      case 'rejected':
        color = Colors.red;
        label = 'Từ chối';
        break;
      default:
        color = Colors.grey;
        label = status;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // _approve: duyệt đề tài, chuyển status sang 'available'
  Future<void> _approve(TopicModel topic) async {
    setState(() => _loadingIds.add(topic.id));
    try {
      await CourseService.instance.approveTopic(topic.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã duyệt đề tài thành công!'),
          backgroundColor: Colors.green,
        ),
      );
      // Reload để cập nhật list
      final lecturerId = context.read<UserProvider>().currentUser?.id ?? '';
      await context.read<TopicProposalProvider>().reload(lecturerId);
      await _loadRelatedNames();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loadingIds.remove(topic.id));
    }
  }

  // _showRejectDialog: nhập lý do từ chối và xóa topic
  void _showRejectDialog(TopicModel topic) {
    var reason = '';
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lý do từ chối'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Nhập lý do từ chối...',
                ),
                maxLines: 3,
                autofocus: true,
                onChanged: (value) => reason = value,
              ),
              const SizedBox(height: 20),
              ConfirmDialogActions(
                confirmText: 'Xác nhận',
                destructive: true,
                onCancel: () => Navigator.pop(ctx),
                onConfirm: () async {
                  final trimmedReason = reason.trim();
                  if (trimmedReason.isEmpty) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                        content: Text('Vui lòng nhập lý do từ chối.'),
                      ),
                    );
                    return;
                  }
                  FocusScope.of(ctx).unfocus();
                  Navigator.pop(ctx);
                  setState(() => _loadingIds.add('${topic.id}_reject'));
                  try {
                    await CourseService.instance.rejectTopic(
                      topic.id,
                      trimmedReason,
                    );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Đã từ chối đề tài!'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    // Reload để cập nhật list
                    final lecturerId =
                        context.read<UserProvider>().currentUser?.id ?? '';
                    await context.read<TopicProposalProvider>().reload(
                      lecturerId,
                    );
                    await _loadRelatedNames();
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Lỗi: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  } finally {
                    if (mounted) {
                      setState(() => _loadingIds.remove('${topic.id}_reject'));
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
