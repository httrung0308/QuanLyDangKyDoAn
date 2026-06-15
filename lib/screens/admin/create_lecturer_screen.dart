import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/admin_service.dart';
import '../../utils/app_constants.dart';

// CreateLecturerScreen: form để admin tạo tài khoản giảng viên mới.
class CreateLecturerScreen extends StatefulWidget {
  const CreateLecturerScreen({super.key});

  @override
  State<CreateLecturerScreen> createState() => _CreateLecturerScreenState();
}

class _CreateLecturerScreenState extends State<CreateLecturerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String? _selectedFaculty;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final account = await AdminService.instance.createLecturerAccount(
        email: _emailCtrl.text.trim(),
        name: _nameCtrl.text.trim(),
        faculty: _selectedFaculty ?? '',
        phone: _phoneCtrl.text.trim(),
      );

      if (!mounted) return;
      await _showCreatedAccountDialog(account);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _showCreatedAccountDialog(CreatedLecturerAccount account) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Đã tạo tài khoản'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${account.email}'),
            const SizedBox(height: 12),
            const Text('Mật khẩu tạm thời'),
            const SizedBox(height: 6),
            SelectableText(
              account.tempPassword.isEmpty
                  ? '(không có)'
                  : account.tempPassword,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            const Text(
              'Giảng viên cần đăng nhập bằng mật khẩu này và đổi mật khẩu sau lần đăng nhập đầu tiên.',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: account.tempPassword.isEmpty
                ? null
                : () async {
                    await Clipboard.setData(
                      ClipboardData(text: account.tempPassword),
                    );
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('Đã sao chép mật khẩu')),
                      );
                    }
                  },
            child: const Text('Sao chép'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Xong'),
          ),
        ],
      ),
    );
  }

  // Khoa: custom FormField + bottom sheet thay vì native dropdown
  Widget _buildFacultyField() {
    return FormField<String>(
      initialValue: _selectedFaculty,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (state) {
        return InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _showFacultyPicker(state),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Khoa / Bộ môn',
              prefixIcon: const Icon(Icons.school_outlined),
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
            child: Text(
              state.value ?? 'Chọn khoa của bạn',
              style: TextStyle(
                color: state.value == null ? Colors.grey[600] : null,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showFacultyPicker(FormFieldState<String> state) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _FacultyPickerSheet(currentSelection: state.value),
    );
    if (selected != null && mounted) {
      state.didChange(selected);
      _selectedFaculty = selected;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo tài khoản giảng viên')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Thông tin hướng dẫn
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withAlpha(60)),
                ),
                child: const Text(
                  'Sau khi tạo tài khoản, hệ thống sẽ tạo mật khẩu tạm thời. '
                  'Gửi mật khẩu này cho giảng viên để đăng nhập lần đầu.',
                  style: TextStyle(fontSize: 13, color: Colors.blue),
                ),
              ),
              const SizedBox(height: 24),

              // Email
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  hintText: 'gv@huit.edu.vn',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Vui lòng nhập email';
                  }
                  final emailRegex = RegExp(r'^[\w.+-]+@[\w.-]+\.[a-z]{2,}$');
                  if (!emailRegex.hasMatch(v.trim())) {
                    return 'Email không hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Họ tên
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên *',
                  prefixIcon: Icon(Icons.person_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Vui lòng nhập họ tên'
                    : null,
              ),
              const SizedBox(height: 16),

              // Khoa / Bộ môn
              _buildFacultyField(),
              const SizedBox(height: 16),

              // Số điện thoại
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại',
                  prefixIcon: Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return null;
                  if (!RegExp(r'^0\d{9}$').hasMatch(v)) {
                    return 'Số điện thoại phải bắt đầu bằng 0 và có 10 chữ số';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Nút tạo tài khoản
              FilledButton.icon(
                onPressed: _isLoading ? null : _submit,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.person_add_outlined),
                label: Text(_isLoading ? 'Đang tạo...' : 'Tạo tài khoản'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// _FacultyPickerSheet: bottom sheet hiển thị danh sách khoa
class _FacultyPickerSheet extends StatelessWidget {
  final String? currentSelection;

  const _FacultyPickerSheet({this.currentSelection});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.80,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Text(
            'Chọn khoa',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: AppConstants.facultyOptions.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 56),
              itemBuilder: (ctx, index) {
                final faculty = AppConstants.facultyOptions[index];
                final isSelected = faculty == currentSelection;
                final primaryColor = Theme.of(ctx).colorScheme.primary;
                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 0,
                  ),
                  leading: CircleAvatar(
                    radius: 14,
                    backgroundColor: isSelected
                        ? primaryColor.withValues(alpha: 0.12)
                        : Colors.grey[100],
                    child: Icon(
                      Icons.school_outlined,
                      size: 14,
                      color: isSelected ? primaryColor : Colors.grey[500],
                    ),
                  ),
                  title: Text(
                    faculty,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: isSelected ? primaryColor : Colors.black87,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check_circle, color: primaryColor, size: 18)
                      : null,
                  onTap: () => Navigator.of(ctx).pop(faculty),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
