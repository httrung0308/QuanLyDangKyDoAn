import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/registration_model.dart';
import '../../providers/registration_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/common/confirm_dialog_actions.dart';
import '../../widgets/common/status_badge_widget.dart';

// RegistrationDetailScreen: xem chi tiết đơn đăng ký đề tài
// Giảng viên/admin có thể duyệt hoặc từ chối trực tiếp từ màn hình này
class RegistrationDetailScreen extends StatefulWidget {
  final RegistrationModel registration;

  const RegistrationDetailScreen({super.key, required this.registration});

  @override
  State<RegistrationDetailScreen> createState() =>
      _RegistrationDetailScreenState();
}

class _RegistrationDetailScreenState extends State<RegistrationDetailScreen> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<UserProvider>().currentUser;
    // Chỉ giảng viên và admin được duyệt/từ chối
    final canReview =
        currentUser?.isLecturer == true || currentUser?.isAdmin == true;

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đăng ký')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildInfoCard(),
          if (widget.registration.isPending && canReview) ...[
            const SizedBox(height: 16),
            _buildActionButtons(context),
          ],
          if (widget.registration.isRejected &&
              widget.registration.rejectionReason.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildRejectionCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    final reg = widget.registration;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    reg.groupName.isNotEmpty ? reg.groupName : reg.groupId,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                ),
                StatusBadgeWidget(status: reg.status),
              ],
            ),
            const Divider(height: 20),
            _infoRow(
              Icons.topic_outlined,
              'Đề tài',
              reg.topicTitle.isNotEmpty ? reg.topicTitle : reg.topicId,
            ),
            const SizedBox(height: 8),
            _infoRow(
              Icons.calendar_today_outlined,
              'Ngày nộp',
              reg.submittedAtDisplay.isNotEmpty ? reg.submittedAtDisplay : '—',
            ),
            if (reg.reviewedAtDisplay.isNotEmpty) ...[
              const SizedBox(height: 8),
              _infoRow(
                Icons.check_circle_outline,
                'Ngày duyệt',
                reg.reviewedAtDisplay,
              ),
            ],
            if (reg.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              _infoRow(Icons.notes_outlined, 'Ghi chú nhóm', reg.description),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRejectionCard() {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: Colors.red, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lý do từ chối',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.registration.rejectionReason,
                    style: const TextStyle(fontSize: 14, color: Colors.red),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isSubmitting ? null : () => _showRejectDialog(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
            child: const Text('Từ chối'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : () => _approve(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Duyệt'),
          ),
        ),
      ],
    );
  }

  Future<void> _approve(BuildContext context) async {
    // Capture context dependencies before async gap
    final provider = context.read<RegistrationProvider>();
    final lecturerId = context.read<UserProvider>().currentUser?.id ?? '';
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (lecturerId.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await provider.approve(widget.registration.id, lecturerId);
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Đã duyệt đăng ký thành công!'),
            backgroundColor: Colors.green,
          ),
        );
        navigator.pop();
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showRejectDialog(BuildContext context) {
    var reason = '';
    // Capture context dependencies before dialog's async gap
    final provider = context.read<RegistrationProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final lecturerId = context.read<UserProvider>().currentUser?.id ?? '';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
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
                    if (lecturerId.isEmpty) return;

                    setState(() => _isSubmitting = true);
                    try {
                      await provider.reject(
                        widget.registration.id,
                        lecturerId,
                        trimmedReason,
                      );
                      if (mounted) {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Đã từ chối đăng ký.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        navigator.pop();
                      }
                    } catch (e) {
                      if (mounted) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('Lỗi: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _isSubmitting = false);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey[500]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 13, color: Colors.grey[700]),
          ),
        ),
      ],
    );
  }
}
