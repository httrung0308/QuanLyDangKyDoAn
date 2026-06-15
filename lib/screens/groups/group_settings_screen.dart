import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/group_model.dart';
import '../../providers/group_provider.dart';
import '../../providers/user_provider.dart';

// GroupSettingsScreen: cài đặt nhóm — xem tên, mã mời QR, giải tán
class GroupSettingsScreen extends StatefulWidget {
  final GroupModel? group;

  const GroupSettingsScreen({super.key, this.group});

  @override
  State<GroupSettingsScreen> createState() => _GroupSettingsScreenState();
}

class _GroupSettingsScreenState extends State<GroupSettingsScreen> {
  late final TextEditingController _nameController;
  bool _dissolving = false;
  bool _savingName = false;

  GroupModel get _group => widget.group!;

  bool get _isLeader =>
      _group.leaderId == context.read<UserProvider>().currentUser?.id;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.group?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: _group.inviteCode));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã sao chép mã mời')));
  }

  Future<void> _dissolveGroup() async {
    if (_dissolving) return;
    setState(() => _dissolving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<GroupProvider>().dissolveGroup(_group.id);
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      messenger.showSnackBar(
        const SnackBar(content: Text('Nhóm đã được giải tán')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _dissolving = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text('Không thể giải tán nhóm: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveName() async {
    final newName = _nameController.text.trim();
    if (!_isLeader ||
        _savingName ||
        newName.isEmpty ||
        newName == _group.name) {
      return;
    }
    setState(() => _savingName = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<GroupProvider>().updateName(_group.id, newName);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Đã cập nhật tên nhóm')),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Không thể cập nhật tên nhóm: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _savingName = false);
    }
  }

  // _confirmDissolve: giải tán nhóm — xóa trên Firestore và quay về trang chủ
  void _confirmDissolve() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Giải tán nhóm'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bạn chắc chắn muốn giải tán "${_group.name}"? Hành động này không thể hoàn tác.',
            ),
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
                      await _dissolveGroup();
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
      appBar: AppBar(title: const Text('Cài đặt nhóm')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSection('Thông tin nhóm', _buildNameSection()),
            const SizedBox(height: 16),
            _buildSection('Mã mời & QR', _buildInviteSection()),
            const SizedBox(height: 16),
            if (_isLeader) _buildDangerZone(),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 12),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildNameSection() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _nameController,
            enabled: _isLeader && !_savingName,
            decoration: const InputDecoration(
              labelText: 'Tên nhóm',
              isDense: true,
            ),
          ),
        ),
        if (_isLeader) ...[
          const SizedBox(width: 8),
          TextButton(
            onPressed: _savingName ? null : _saveName,
            child: _savingName
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Lưu'),
          ),
        ],
      ],
    );
  }

  Widget _buildInviteSection() {
    final code = _group.inviteCode;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  code.isNotEmpty ? code : '--------',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 4,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.copy_outlined),
              tooltip: 'Sao chép mã mời',
              onPressed: _copyCode,
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (code.isNotEmpty)
          Center(
            child: QrImageView(data: code, version: QrVersions.auto, size: 180),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _copyCode,
          icon: const Icon(Icons.share_outlined),
          label: const Text('Chia sẻ mã mời'),
        ),
      ],
    );
  }

  Widget _buildDangerZone() {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red),
          ),
          onPressed: _dissolving ? null : _confirmDissolve,
          icon: _dissolving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.delete_forever_outlined),
          label: Text(_dissolving ? 'Đang giải tán...' : 'Giải tán nhóm'),
        ),
      ),
    );
  }
}
