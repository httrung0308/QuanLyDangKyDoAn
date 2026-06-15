import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/api/api_exception.dart';
import '../../models/group_model.dart';
import '../../models/registration_model.dart';
import '../../models/topic_attachment_model.dart';
import '../../models/topic_model.dart';
import '../../providers/group_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/course_service.dart';
import '../../services/group_service.dart';
import '../../services/registration_service.dart';
import '../../services/topic_attachment_storage_service.dart';
import '../../services/topic_service.dart';
import '../../widgets/common/confirm_dialog_actions.dart';
import '../../widgets/common/status_badge_widget.dart';

// TopicDetailScreen: màn hình chi tiết một đề tài
// StatefulWidget để quản lý trạng thái đăng ký (submitting)
class TopicDetailScreen extends StatefulWidget {
  final TopicModel? topic;
  const TopicDetailScreen({super.key, this.topic});

  @override
  State<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends State<TopicDetailScreen> {
  bool _submitting = false;
  bool _loadingTopic = false;
  bool _attachmentBusy = false;
  double _attachmentProgress = 0;
  TopicModel? _topic;
  List<RegistrationModel> _registrations = [];
  bool _loadingRegistrations = true;
  bool _loadingRegistrationEligibility = true;
  bool _groupHasRegistrationInCourse = false;
  // _proposingGroup: lưu thông tin nhóm đề xuất cho custom topics
  GroupModel? _proposingGroup;

  @override
  void initState() {
    super.initState();
    _topic = widget.topic;
    _loadTopicDetail();
    _loadRegistrations(_topic);
    _loadRegistrationEligibility(_topic);
  }

  Future<void> _loadTopicDetail() async {
    final id = widget.topic?.id;
    if (id == null || id.isEmpty) return;
    setState(() => _loadingTopic = true);
    final detail = await TopicService.instance.getTopicRest(id);
    if (!mounted) return;
    setState(() {
      _topic = detail ?? _topic;
      _loadingTopic = false;
    });
    await _loadRegistrations(_topic);
    await _loadRegistrationEligibility(_topic);
  }

  Future<void> _loadRegistrations(TopicModel? t) async {
    if (t == null) return;
    try {
      final regs = <RegistrationModel>[];
      // Nếu là custom topic có proposingGroupId, lấy thông tin nhóm đề xuất
      GroupModel? proposingGroup;
      if (t.isCustom && t.proposingGroupId.isNotEmpty) {
        proposingGroup = await GroupService.instance.getGroupById(
          t.proposingGroupId,
        );
      }
      if (mounted) {
        setState(() {
          _registrations = regs;
          _proposingGroup = proposingGroup;
          _loadingRegistrations = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingRegistrations = false);
    }
  }

  Future<void> _loadRegistrationEligibility(TopicModel? t) async {
    if (t == null) return;
    final user = context.read<UserProvider>().currentUser;
    if (user == null || user.isLecturer || user.isAdmin) {
      if (mounted) setState(() => _loadingRegistrationEligibility = false);
      return;
    }
    final group = context
        .read<GroupProvider>()
        .myGroups
        .where((g) => g.courseId == t.courseId)
        .firstOrNull;
    if (group == null) {
      if (mounted) setState(() => _loadingRegistrationEligibility = false);
      return;
    }
    try {
      final hasRegistration = await RegistrationService.instance
          .groupHasRegistrationInCourse(group.id, t.courseId);
      if (!mounted) return;
      setState(() {
        _groupHasRegistrationInCourse = hasRegistration;
        _loadingRegistrationEligibility = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingRegistrationEligibility = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _topic;
    if (t == null) {
      return const Scaffold(body: Center(child: Text('Không tìm thấy đề tài')));
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (_canDeleteTopic(t))
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _handleDeleteTopic(t),
              tooltip: 'Xóa đề tài',
            ),
        ],
      ),
      // ListView với padding bottom 100 để nội dung không bị FAB che
      body: _loadingTopic
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                _buildStatusRow(t), // hàng badge trạng thái
                const SizedBox(height: 12),
                _buildInfoCard(t), // thẻ thông tin số lượng nhóm
                const SizedBox(height: 12),
                _buildRegistrationsSection(), // danh sách nhóm đã đăng ký
                const SizedBox(height: 12),
                _buildTechSection(t), // danh sách chip công nghệ
                const SizedBox(height: 12),
                _buildDescSection(t), // mô tả đề tài
                const SizedBox(height: 12),
                _buildFilesSection(t), // tài liệu đính kèm
              ],
            ),
      // bottomNavigationBar: widget cố định ở cuối màn hình
      bottomNavigationBar: _buildBottomBar(context, t),
    );
  }

  // _buildRegistrationsSection: hiển thị danh sách nhóm đã đăng ký đề tài
  Widget _buildRegistrationsSection() {
    if (_loadingRegistrations) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    // Danh sách items để hiển thị (Custom topic: nhóm đề xuất + registrations thường)
    final List<Widget> groupItems = [];

    // Nếu là custom topic có nhóm đề xuất, hiển thị trước
    if (_proposingGroup != null) {
      groupItems.add(
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: Colors.purple[100],
            child: Text(
              _proposingGroup!.name.isNotEmpty ? _proposingGroup!.name[0] : '?',
            ),
          ),
          title: Text(
            _proposingGroup!.name.isNotEmpty
                ? _proposingGroup!.name
                : 'Nhóm không tên',
          ),
          subtitle: const Text('Nhóm đề xuất • Đã assign'),
          trailing: const Icon(Icons.star, color: Colors.purple),
        ),
      );
    }

    // Thêm các registration (pending + approved)
    final activeRegs = _registrations
        .where((r) => !r.isRejected && !r.isCancelled)
        .toList();
    for (final r in activeRegs) {
      groupItems.add(
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: r.isApproved
                ? Colors.green[100]
                : Colors.orange[100],
            child: Text(r.groupName.isNotEmpty ? r.groupName[0] : '?'),
          ),
          title: Text(r.groupName.isNotEmpty ? r.groupName : 'Nhóm không tên'),
          subtitle: Text(
            r.isApproved
                ? 'Đã duyệt • ${r.submittedAtDisplay}'
                : 'Chờ duyệt • ${r.submittedAtDisplay}',
          ),
          trailing: Icon(
            r.isApproved ? Icons.check_circle : Icons.pending,
            color: r.isApproved ? Colors.green : Colors.orange,
          ),
        ),
      );
    }

    if (groupItems.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.grey[500]),
              const SizedBox(width: 12),
              Text(
                'Chưa có nhóm đăng ký',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nhóm đã đăng ký (${groupItems.length})',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const Divider(height: 16),
            ...groupItems,
          ],
        ),
      ),
    );
  }

  // _buildStatusRow: hàng các badge trạng thái (độ khó, trạng thái, tự chọn)
  Widget _buildStatusRow(TopicModel t) {
    // Khi topic đã đầy (isFull=true), hiển thị badge "Đầy chỗ" bất kể status field
    final effectiveStatus = t.isFull ? 'full' : t.status;
    return Row(
      children: [
        StatusBadgeWidget(status: t.difficulty), // 'easy', 'medium', 'hard'
        const SizedBox(width: 8),
        StatusBadgeWidget(
          status: effectiveStatus,
        ), // 'Còn chỗ', 'Đầy chỗ', 'Đã đóng'
        // spread ...[]: thêm các widget vào Row khi điều kiện đúng
        if (t.isCustom) ...[
          const SizedBox(width: 8),
          const StatusBadgeWidget(status: 'custom'),
        ],
      ],
    );
  }

  // _buildInfoCard: thẻ thông tin số lượng nhóm
  Widget _buildInfoCard(TopicModel t) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _row(Icons.group_outlined, 'Tối đa', '${t.maxGroups} nhóm'),
            const Divider(height: 16),
            _row(
              Icons.how_to_reg_outlined,
              'Đã đăng ký',
              '${t.currentGroups} nhóm',
            ),
            const Divider(height: 16),
            _row(
              Icons.event_available_outlined,
              'Còn lại',
              '${t.remainingSlots} chỗ', // getter tính toán từ maxGroups - currentGroups
            ),
          ],
        ),
      ),
    );
  }

  // _row: helper tạo dòng icon + nhãn + giá trị, căn lề phải cho giá trị
  Widget _row(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[500]),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            // textAlign.end: căn phải nội dung trong Expanded
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  // _buildTechSection: danh sách Chip công nghệ dùng trong đề tài
  Widget _buildTechSection(TopicModel t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Công nghệ',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 8),
        // Wrap: tự động xuống dòng khi hết chỗ (khác Row)
        Wrap(
          spacing: 8, // khoảng cách ngang giữa các chip
          runSpacing: 6, // khoảng cách dọc giữa các hàng
          children: t.technologies
              .map(
                // Chip: widget nhỏ hình viên thuốc để hiển thị thẻ tag
                (tech) => Chip(
                  label: Text(tech),
                  labelStyle: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                  backgroundColor: Colors.grey[200],
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  // _buildDescSection: phần mô tả đề tài
  Widget _buildDescSection(TopicModel t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mô tả',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 8),
        Text(
          t.description.isEmpty ? 'Không có mô tả.' : t.description,
          // height: 1.5 = line-height 150% cho dễ đọc
          style: const TextStyle(fontSize: 14, height: 1.5),
        ),
      ],
    );
  }

  // _buildFilesSection: danh sách tài liệu đính kèm
  Widget _buildFilesSection(TopicModel topic) {
    final attachments = topic.attachments;
    final canManage = _canManageAttachments(topic);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Tài liệu đính kèm',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
            if (canManage)
              IconButton(
                tooltip: 'Thêm tài liệu',
                icon: _attachmentBusy
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          value: _attachmentProgress == 0
                              ? null
                              : _attachmentProgress,
                        ),
                      )
                    : const Icon(Icons.upload_file_outlined),
                onPressed: _attachmentBusy
                    ? null
                    : () => _pickAndUploadAttachment(topic),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (attachments.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.attach_file_outlined, color: Colors.grey[500]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Chưa có tài liệu đính kèm',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: attachments.map((attachment) {
                return ListTile(
                  leading: const Icon(Icons.attach_file_outlined),
                  title: Text(attachment.fileName),
                  subtitle: Text(attachment.extension.toUpperCase()),
                  trailing: canManage
                      ? IconButton(
                          tooltip: 'Xóa tài liệu',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: _attachmentBusy
                              ? null
                              : () => _deleteAttachment(attachment),
                        )
                      : const Icon(Icons.open_in_new_outlined),
                  onTap: () => _openAttachment(attachment.downloadUrl),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  bool _canManageAttachments(TopicModel topic) {
    final user = context.read<UserProvider>().currentUser;
    if (user == null) return false;
    if (user.isAdmin) return true;
    return user.isLecturer && user.id == topic.lecturerId;
  }

  Future<void> _pickAndUploadAttachment(TopicModel topic) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'pptx', 'jpg', 'jpeg', 'png', 'zip'],
    );
    if (result == null || result.files.isEmpty) return;
    final filePath = result.files.first.path;
    if (filePath == null) return;

    setState(() {
      _attachmentBusy = true;
      _attachmentProgress = 0;
    });
    TopicAttachmentModel? uploaded;
    try {
      uploaded = await TopicAttachmentStorageService.instance.upload(
        topicId: topic.id,
        file: File(filePath),
        onProgress: (progress) {
          if (mounted) setState(() => _attachmentProgress = progress);
        },
      );
      await TopicService.instance.createAttachmentMetadata(
        topicId: topic.id,
        fileName: uploaded.fileName,
        downloadUrl: uploaded.downloadUrl,
        storagePath: uploaded.storagePath,
        fileType: uploaded.fileType,
        sizeBytes: uploaded.sizeBytes,
      );
      await _loadTopicDetail();
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Đã thêm tài liệu đính kèm')),
      );
    } catch (e) {
      if (uploaded != null) {
        try {
          await TopicAttachmentStorageService.instance.delete(
            uploaded.storagePath,
          );
        } catch (_) {}
      }
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Lỗi upload: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _attachmentBusy = false;
          _attachmentProgress = 0;
        });
      }
    }
  }

  Future<void> _deleteAttachment(TopicAttachmentModel attachment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa tài liệu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bạn có chắc muốn xóa "${attachment.fileName}"?'),
            const SizedBox(height: 20),
            ConfirmDialogActions(
              confirmText: 'Xóa',
              destructive: true,
              onCancel: () => Navigator.pop(ctx, false),
              onConfirm: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _attachmentBusy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await TopicAttachmentStorageService.instance.delete(
        attachment.storagePath,
      );
      await TopicService.instance.deleteAttachmentMetadata(attachment.id);
      await _loadTopicDetail();
      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(content: Text('Đã xóa tài liệu')));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Lỗi xóa: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _attachmentBusy = false);
    }
  }

  Future<void> _openAttachment(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể mở tài liệu đính kèm')),
      );
    }
  }

  // _buildBottomBar: thanh nút đăng ký cố định ở cuối màn hình
  Widget _buildBottomBar(BuildContext context, TopicModel t) {
    final canRegister = _canRegisterTopic(t);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: (!canRegister || _submitting)
              ? null
              : () => _showRegisterDialog(context, t),
          icon: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(_getButtonIcon(t)),
          label: Text(_getButtonLabel(t)),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ),
    );
  }

  bool _canRegisterTopic(TopicModel t) {
    if (!t.isAvailable) return false;
    final user = context.read<UserProvider>().currentUser;
    if (user == null) return false;
    if (user.isLecturer || user.isAdmin) {
      return false; // lecturers don't register
    }
    final groups = context.read<GroupProvider>().myGroups;
    final myGroup = groups.where((g) => g.courseId == t.courseId).firstOrNull;
    if (myGroup == null) return false;
    if (_loadingRegistrationEligibility || _groupHasRegistrationInCourse) {
      return false;
    }
    // Không được đăng ký đề tài mà nhóm mình đã đề xuất
    if (t.proposingGroupId == myGroup.id) return false;
    return true;
  }

  bool _canDeleteTopic(TopicModel t) {
    final user = context.read<UserProvider>().currentUser;
    return user != null && (user.isLecturer || user.isAdmin);
  }

  Future<void> _handleDeleteTopic(TopicModel t) async {
    final requiresReason = t.currentGroups > 0 && t.status != 'rejected';
    final cancellationReason = await showDialog<String>(
      context: context,
      builder: (ctx) {
        var reason = '';
        var showReasonError = false;
        return StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: const Text('Xóa đề tài'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bạn có chắc muốn xóa đề tài "${t.title}" không?\n'
                  '${requiresReason ? 'Các nhóm đã đăng ký sẽ được thông báo về việc hủy đề tài.' : 'Hành động này không thể hoàn tác.'}',
                ),
                if (requiresReason) ...[
                  const SizedBox(height: 16),
                  TextField(
                    autofocus: true,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Lý do hủy đề tài',
                      alignLabelWithHint: true,
                      errorText: showReasonError ? 'Vui lòng nhập lý do' : null,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) => reason = value,
                  ),
                ],
                const SizedBox(height: 20),
                ConfirmDialogActions(
                  confirmText: 'Xóa',
                  destructive: true,
                  onCancel: () => Navigator.pop(ctx),
                  onConfirm: () {
                    final trimmedReason = reason.trim();
                    if (requiresReason && trimmedReason.isEmpty) {
                      setDialogState(() => showReasonError = true);
                      return;
                    }
                    FocusScope.of(ctx).unfocus();
                    Navigator.pop(ctx, trimmedReason);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (cancellationReason == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await CourseService.instance.deleteTopic(
        t.id,
        notifyGroups: requiresReason,
        cancellationReason: cancellationReason,
      );
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              requiresReason
                  ? 'Đã xóa đề tài và thông báo cho các nhóm.'
                  : 'Đã xóa đề tài.',
            ),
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
    }
  }

  String _getButtonLabel(TopicModel t) {
    if (_loadingRegistrationEligibility) return 'Đang kiểm tra đăng ký';
    if (_groupHasRegistrationInCourse) {
      return 'Nhóm đã có đề tài trong môn học này';
    }
    if (t.isFull) return 'Hết chỗ đăng ký';
    if (!t.isAvailable) return 'Chưa mở đăng ký';
    if (t.proposingGroupId.isNotEmpty) {
      final groups = context.read<GroupProvider>().myGroups;
      final myGroup = groups.where((g) => g.courseId == t.courseId).firstOrNull;
      if (myGroup != null && t.proposingGroupId == myGroup.id) {
        return 'Đề tài của nhóm bạn';
      }
    }
    return 'Đăng ký đề tài này';
  }

  IconData _getButtonIcon(TopicModel t) {
    if (_loadingRegistrationEligibility) return Icons.hourglass_empty;
    if (_groupHasRegistrationInCourse) return Icons.lock_outline;
    if (t.isFull) return Icons.block;
    if (t.proposingGroupId.isNotEmpty) {
      final groups = context.read<GroupProvider>().myGroups;
      final myGroup = groups.where((g) => g.courseId == t.courseId).firstOrNull;
      if (myGroup != null && t.proposingGroupId == myGroup.id) {
        return Icons.info_outline;
      }
    }
    return Icons.assignment_outlined;
  }

  // _showRegisterDialog: chọn nhóm từ GroupProvider (dữ liệu thật) để đăng ký
  void _showRegisterDialog(BuildContext context, TopicModel t) {
    // Lấy nhóm của user trong cùng courseId với đề tài
    final myGroups = context
        .read<GroupProvider>()
        .myGroups
        .where((g) => g.courseId == t.courseId)
        .toList();
    final messenger = ScaffoldMessenger.of(context);

    if (myGroups.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Bạn chưa có nhóm trong môn học này')),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chọn nhóm để đăng ký'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: myGroups.map((g) {
            return ListTile(
              title: Text(g.name),
              subtitle: Text('${g.memberIds.length} thành viên'),
              onTap: () async {
                Navigator.pop(ctx);
                setState(() => _submitting = true);
                try {
                  final reg = RegistrationModel.full(
                    id: '',
                    groupId: g.id,
                    topicId: t.id,
                    courseId: t.courseId,
                    groupName: g.name,
                    topicTitle: t.title,
                  );
                  await RegistrationService.instance.registerForTopic(
                    reg,
                    t.isCustom,
                  );
                  if (context.mounted) {
                    setState(() => _groupHasRegistrationInCourse = true);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          'Đã đăng ký thành công "${t.title}" cho nhóm ${g.name}',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(_registrationErrorMessage(e)),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } finally {
                  if (mounted) setState(() => _submitting = false);
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
        ],
      ),
    );
  }

  String _registrationErrorMessage(Object error) {
    if (error is DioException && error.error is AppException) {
      return (error.error as AppException).userMessage();
    }
    if (error is AppException) return error.userMessage();
    return 'Không thể đăng ký đề tài. Vui lòng thử lại.';
  }
}
