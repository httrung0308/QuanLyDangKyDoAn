import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../providers/group_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/group_service.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/confirm_dialog_actions.dart';

// JoinGroupScreen: tham gia nhóm qua mã mời hoặc QR bằng REST backend.
class JoinGroupScreen extends StatefulWidget {
  const JoinGroupScreen({super.key});

  @override
  State<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends State<JoinGroupScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _codeController = TextEditingController();
  bool _isJoining = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  // _lookupAndJoin: tham gia trực tiếp qua mã mời bằng REST backend
  Future<void> _lookupAndJoin() async {
    final code = _codeController.text.trim();
    if (code.isEmpty || _isJoining) return;

    final userId = context.read<UserProvider>().currentUser?.id ?? '';
    if (userId.isEmpty) return;

    setState(() => _isJoining = true);
    GroupModel? preview;
    try {
      preview = await GroupService.instance.findByInviteCode(code);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isJoining = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không tìm thấy nhóm: $e'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirmed = await _confirmJoin(code, preview);
    if (confirmed != true || !mounted) {
      if (mounted) setState(() => _isJoining = false);
      return;
    }

    final groupProvider = context.read<GroupProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final group = await groupProvider.joinByCode(code, userId);
      if (!mounted || group == null) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Đã tham gia nhóm thành công!')),
      );
      navigator.pushNamed(AppConstants.routeGroupDetail, arguments: group);
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  Future<bool?> _confirmJoin(String code, GroupModel? preview) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tham gia nhóm'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              preview == null
                  ? 'Bạn có muốn tham gia nhóm bằng mã "$code" không?'
                  : 'Bạn có muốn tham gia "${preview.name}" (${preview.memberCount} thành viên) không?',
            ),
            const SizedBox(height: 20),
            ConfirmDialogActions(
              confirmText: 'Tham gia',
              onCancel: () => Navigator.pop(ctx, false),
              onConfirm: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tham gia nhóm'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Nhập mã'),
            Tab(text: 'Quét QR'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildCodeTab(), _buildQrTab()],
      ),
    );
  }

  Widget _buildCodeTab() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingStandard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          const Icon(Icons.vpn_key_outlined, size: 56, color: Colors.blueGrey),
          const SizedBox(height: 16),
          const Text(
            'Nhập mã mời (8 ký tự)',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _codeController,
            decoration: const InputDecoration(
              labelText: 'Mã mời',
              hintText: 'Ví dụ: ALPHA001',
              prefixIcon: Icon(Icons.tag),
            ),
            maxLength: 8,
            textCapitalization: TextCapitalization.characters,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _isJoining ? null : _lookupAndJoin,
            child: _isJoining
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Tham gia'),
          ),
        ],
      ),
    );
  }

  Widget _buildQrTab() {
    return Stack(
      children: [
        MobileScanner(
          onDetect: (capture) {
            if (_isJoining) return;
            final barcodes = capture.barcodes;
            if (barcodes.isEmpty) return;
            final code = barcodes.first.rawValue;
            if (code == null || code.isEmpty) return;
            _codeController.text = code;
            _lookupAndJoin();
          },
        ),
        Positioned(
          bottom: 32,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Text(
                'Hướng camera vào mã QR',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
