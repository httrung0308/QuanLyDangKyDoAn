import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/group_model.dart';

// GroupInviteSheet: bottom sheet mời thành viên vào nhóm
// Hỗ trợ: mã mời + copy, hiện QR code
class GroupInviteSheet extends StatefulWidget {
  final GroupModel group;
  const GroupInviteSheet({super.key, required this.group});

  @override
  State<GroupInviteSheet> createState() => _GroupInviteSheetState();
}

class _GroupInviteSheetState extends State<GroupInviteSheet> {
  bool _showQR = false;

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: widget.group.inviteCode));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã sao chép mã mời')));
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, ctrl) => Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
            child: Row(
              children: [
                const Text(
                  'Mời thành viên',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              controller: ctrl,
              padding: const EdgeInsets.all(16),
              children: [
                _buildCodeSection(),
                const SizedBox(height: 12),
                _buildQRSection(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeSection() {
    final code = widget.group.inviteCode;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.tag, size: 18),
                SizedBox(width: 8),
                Text(
                  'Mã mời',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Text(
                      code.isEmpty ? '--------' : code,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filled(
                  onPressed: code.isEmpty ? null : _copyCode,
                  icon: const Icon(Icons.copy),
                  tooltip: 'Sao chép',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQRSection() {
    final code = widget.group.inviteCode;
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.qr_code_2),
            title: const Text('Mã QR'),
            subtitle: const Text(
              'Quét để tham gia nhóm',
              style: TextStyle(fontSize: 12),
            ),
            trailing: TextButton(
              onPressed: code.isEmpty
                  ? null
                  : () => setState(() => _showQR = !_showQR),
              child: Text(_showQR ? 'Ẩn' : 'Hiện'),
            ),
          ),
          if (_showQR && code.isNotEmpty) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: QrImageView(
                data: code,
                version: QrVersions.auto,
                size: 200,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
