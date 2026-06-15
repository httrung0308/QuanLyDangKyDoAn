import 'package:flutter/material.dart';
import '../../models/course_model.dart';
import '../../models/registration_model.dart';
import '../../services/registration_service.dart';
import '../../widgets/common/confirm_dialog_actions.dart';
import '../../widgets/common/status_badge_widget.dart';

class RegistrationApprovalScreen extends StatefulWidget {
  const RegistrationApprovalScreen({super.key, required this.course});

  final CourseModel course;

  @override
  State<RegistrationApprovalScreen> createState() =>
      _RegistrationApprovalScreenState();
}

class _RegistrationApprovalScreenState
    extends State<RegistrationApprovalScreen> {
  List<RegistrationModel> _registrations = [];
  final Set<String> _loadingIds = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final registrations = await RegistrationService.instance
          .getPendingRegistrationsByCourse(widget.course.id);
      if (!mounted) return;
      setState(() {
        _registrations = registrations;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _approve(RegistrationModel registration) async {
    setState(() => _loadingIds.add(registration.id));
    try {
      await RegistrationService.instance.approveRegistration(
        registration.id,
        '',
        registration.topicId,
      );
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã duyệt đăng ký.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loadingIds.remove(registration.id));
    }
  }

  void _showRejectDialog(RegistrationModel registration) {
    var reason = '';
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Từ chối đăng ký'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Nhập lý do từ chối',
                ),
                maxLines: 3,
                autofocus: true,
                onChanged: (value) => reason = value,
              ),
              const SizedBox(height: 20),
              ConfirmDialogActions(
                confirmText: 'Từ chối',
                destructive: true,
                onCancel: () => Navigator.pop(ctx),
                onConfirm: () async {
                  final trimmedReason = reason.trim();
                  if (trimmedReason.isEmpty) return;
                  FocusScope.of(ctx).unfocus();
                  Navigator.pop(ctx);
                  await _reject(registration, trimmedReason);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _reject(RegistrationModel registration, String reason) async {
    setState(() => _loadingIds.add(registration.id));
    try {
      await RegistrationService.instance.rejectRegistration(
        registration.id,
        '',
        reason,
      );
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã từ chối đăng ký.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loadingIds.remove(registration.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Duyệt đăng ký - ${widget.course.code}')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _registrations.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 160),
                        Center(child: Text('Không có đăng ký chờ duyệt.')),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _registrations.length,
                      itemBuilder: (_, index) =>
                          _buildRegistrationCard(_registrations[index]),
                    ),
            ),
    );
  }

  Widget _buildRegistrationCard(RegistrationModel registration) {
    final loading = _loadingIds.contains(registration.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    registration.groupName.isNotEmpty
                        ? registration.groupName
                        : registration.groupId,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                StatusBadgeWidget(status: registration.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              registration.topicTitle.isNotEmpty
                  ? registration.topicTitle
                  : registration.topicId,
            ),
            if (registration.submittedAtDisplay.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                registration.submittedAtDisplay,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: loading
                        ? null
                        : () => _showRejectDialog(registration),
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
                    onPressed: loading ? null : () => _approve(registration),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Duyệt'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
