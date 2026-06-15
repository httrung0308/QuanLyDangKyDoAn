import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/registration_model.dart';
import '../../models/topic_model.dart';
import '../../providers/user_provider.dart';
import '../../services/course_service.dart';
import '../../services/registration_service.dart';
import '../../utils/app_constants.dart';
import '../common/confirm_dialog_actions.dart';
import '../common/status_badge_widget.dart';
import 'package:provider/provider.dart';

// GroupRegistrationTab: tab đăng ký đề tài của nhóm
// Tải đề tài theo courseId của nhóm, cho phép đăng ký trực tiếp
class GroupRegistrationTab extends StatefulWidget {
  final GroupModel group;
  const GroupRegistrationTab({super.key, required this.group});

  @override
  State<GroupRegistrationTab> createState() => _GroupRegistrationTabState();
}

class _GroupRegistrationTabState extends State<GroupRegistrationTab> {
  List<RegistrationModel> _registrations = [];
  List<TopicModel> _topics = [];
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    // addPostFrameCallback: đảm bảo widget đã build xong trước khi gọi setState
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  // Tải song song registrations + topics theo courseId của nhóm
  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        RegistrationService.instance.getRegistrationsForGroup(widget.group.id),
        CourseService.instance.getAvailableTopics(widget.group.courseId),
      ]);
      if (mounted) {
        setState(() {
          _registrations = results[0] as List<RegistrationModel>;
          _topics = results[1] as List<TopicModel>;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Đăng ký đề tài có sẵn: backend giữ slot và duyệt ngay trong một transaction.
  Future<void> _submitRegistration(TopicModel topic) async {
    setState(() => _submitting = true);
    try {
      final reg = RegistrationModel.full(
        id: '',
        groupId: widget.group.id,
        topicId: topic.id,
        courseId: widget.group.courseId,
        groupName: widget.group.name,
        topicTitle: topic.title,
      );
      await RegistrationService.instance.submitRegistration(reg);
      await _loadData(); // tải lại sau khi đăng ký thành công
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã đăng ký đề tài "${topic.title}"'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _cancelRegistration(RegistrationModel reg) async {
    setState(() => _submitting = true);
    try {
      await RegistrationService.instance.cancelRegistration(reg.id);
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã hủy đăng ký đề tài'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _confirmCancel(RegistrationModel reg) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hủy đăng ký'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bạn có chắc muốn hủy đăng ký đề tài này?'),
            const SizedBox(height: 20),
            ConfirmDialogActions(
              cancelText: 'Không',
              confirmText: 'Hủy đăng ký',
              destructive: true,
              onCancel: () => Navigator.pop(ctx, false),
              onConfirm: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    ).then((confirmed) {
      if (confirmed == true) _cancelRegistration(reg);
    });
  }

  // Hiển thị dialog xác nhận trước khi đăng ký
  void _confirmRegister(TopicModel topic) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận đăng ký'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Đăng ký đề tài "${topic.title}" cho nhóm "${widget.group.name}"?',
            ),
            const SizedBox(height: 20),
            ConfirmDialogActions(
              confirmText: 'Xác nhận',
              onCancel: () => Navigator.pop(ctx, false),
              onConfirm: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    ).then((confirmed) {
      if (confirmed == true) _submitRegistration(topic);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final active = _registrations
        .where((r) => r.status != 'rejected' && r.status != 'cancelled')
        .toList();
    final rejected = _registrations.where((r) => r.isRejected).toList();

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (active.isNotEmpty)
            _buildActiveRegCard(active.first)
          else
            _buildTopicPicker(),
          if (rejected.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Lịch sử từ chối',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            ...rejected.map((r) => _buildRejectedCard(r)),
          ],
        ],
      ),
    );
  }

  // Card đơn đăng ký đang hoạt động
  Widget _buildActiveRegCard(RegistrationModel reg) {
    final userId = context.read<UserProvider>().currentUser?.id;
    final canCancel = reg.isPending && userId == widget.group.leaderId;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.topic_outlined, size: 18, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    reg.topicTitle.isNotEmpty ? reg.topicTitle : reg.topicId,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
                StatusBadgeWidget(status: reg.status),
              ],
            ),
            const SizedBox(height: 10),
            _infoRow(
              Icons.calendar_today_outlined,
              'Ngày đăng ký: ${reg.submittedAtDisplay}',
            ),
            if (reg.isApproved && reg.reviewedAtDisplay.isNotEmpty) ...[
              const SizedBox(height: 6),
              _infoRow(
                Icons.check_circle_outline,
                'Ngày duyệt: ${reg.reviewedAtDisplay}',
              ),
            ],
            if (canCancel) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: _submitting ? null : () => _confirmCancel(reg),
                  icon: const Icon(Icons.cancel_outlined, size: 18),
                  label: const Text('Hủy đăng ký'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Danh sách đề tài để chọn đăng ký (thay thế navigate sang màn hình khác)
  Widget _buildTopicPicker() {
    if (_topics.isEmpty) {
      return Column(
        children: [
          const SizedBox(height: 32),
          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Chưa có đề tài nào trong môn học này',
            style: TextStyle(fontSize: 15, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Chọn đề tài để đăng ký',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 12),
        ..._topics.map((topic) => _buildTopicItem(topic)),
      ],
    );
  }

  Widget _buildTopicItem(TopicModel topic) {
    final canRegister = topic.isAvailable;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Phần bên trái: ấn vào để xem chi tiết đề tài
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppConstants.routeTopicDetail,
                  arguments: topic,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            topic.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        StatusBadgeWidget(status: topic.difficulty),
                        const SizedBox(width: 8),
                        Text(
                          'Còn ${topic.remainingSlots}/${topic.maxGroups} chỗ',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            _submitting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : ElevatedButton(
                    onPressed: canRegister
                        ? () => _confirmRegister(topic)
                        : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                    ),
                    child: Text(topic.isFull ? 'Hết chỗ' : 'Đăng ký'),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildRejectedCard(RegistrationModel reg) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reg.topicTitle.isNotEmpty ? reg.topicTitle : reg.topicId,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (reg.rejectionReason.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Lý do: ${reg.rejectionReason}',
                style: TextStyle(fontSize: 13, color: Colors.red[700]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[500]),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
      ],
    ),
  );
}
