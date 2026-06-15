import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import '../../providers/group_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/common/user_avatar_widget.dart';
import '../../services/user_service.dart';
import '../../services/storage_service.dart';
import '../../utils/app_constants.dart';

// EditProfileScreen: màn hình chỉnh sửa hồ sơ cá nhân
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phoneController;
  late final TextEditingController _nameController;
  late final TextEditingController _classController;
  late final TextEditingController _mssvController;
  late final TextEditingController _academicYearController;
  String? _selectedFaculty;
  bool _saving = false;
  bool _isLecturer = false;
  bool _uploadingAvatar = false;
  String? _newAvatarUrl;
  File? _avatarPreviewFile;

  Future<void> _refreshCurrentUserCaches(UserProvider userProvider) async {
    await userProvider.reload();
    final refreshedUser = userProvider.currentUser;
    if (refreshedUser == null || !mounted) return;
    try {
      await context.read<GroupProvider>().reload(refreshedUser.id);
    } catch (e) {
      debugPrint(
        '[EditProfileScreen] refresh groups after profile update failed: $e',
      );
    }
  }

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().currentUser;
    _isLecturer = user?.isLecturer ?? false;
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _classController = TextEditingController(text: user?.className ?? '');
    _selectedFaculty = AppConstants.facultyOptions.contains(user?.faculty)
        ? user?.faculty
        : null;
    _mssvController = TextEditingController(text: user?.mssv ?? '');
    _academicYearController = TextEditingController(
      text: user?.academicYear ?? '',
    );
    // Lecturers can edit their displayName (handle 'name' field from Cloud Function)
    _nameController = TextEditingController(text: user?.displayName ?? '');
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _classController.dispose();
    _mssvController.dispose();
    _academicYearController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 512,
    );
    if (picked == null || !mounted) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Cắt ảnh đại diện',
          toolbarColor: Colors.blue,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
        ),
        IOSUiSettings(title: 'Cắt ảnh đại diện', aspectRatioLockEnabled: true),
      ],
    );

    if (cropped == null || !mounted) return;

    setState(() {
      _avatarPreviewFile = File(cropped.path);
      _uploadingAvatar = true;
    });

    // Upload immediately and show progress
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đang tải ảnh lên...')));
    }

    try {
      final userProvider = context.read<UserProvider>();
      final user = userProvider.currentUser;
      if (user == null) return;

      final downloadUrl = await StorageService.instance.uploadAvatar(
        userId: user.id,
        file: _avatarPreviewFile!,
      );

      if (!mounted) return;

      // Update user with new avatarUrl
      user.avatarUrl = downloadUrl;
      await UserService.instance.updateCurrentUser(user);
      if (!mounted) return;
      await _refreshCurrentUserCaches(userProvider);

      setState(() {
        _newAvatarUrl = downloadUrl;
        _uploadingAvatar = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đổi avatar thành công!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi tải ảnh: $e')));
      }
      setState(() {
        _avatarPreviewFile = null;
        _uploadingAvatar = false;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final userProvider = context.read<UserProvider>();
      final user = userProvider.currentUser;
      if (user != null) {
        user.phone = _phoneController.text;
        // Lecturers can update their displayName
        if (_isLecturer && _nameController.text.isNotEmpty) {
          user.displayName = _nameController.text;
        }
        // Save student-specific fields for students
        if (!_isLecturer) {
          user.displayName = _nameController.text;
          user.className = _classController.text;
          user.faculty = _selectedFaculty!;
          user.mssv = _mssvController.text;
          user.academicYear = _academicYearController.text;
        }
        await UserService.instance.updateCurrentUser(user);
        await _refreshCurrentUserCaches(userProvider);
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã cập nhật hồ sơ!')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final isLecturer = user?.isLecturer ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Chỉnh sửa hồ sơ')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    UserAvatarWidget(
                      avatarUrl: _newAvatarUrl ?? user?.avatarUrl,
                      displayName: user?.displayName ?? '',
                      size: 88,
                      imageProvider: _avatarPreviewFile == null
                          ? null
                          : FileImage(_avatarPreviewFile!),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: _uploadingAvatar
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 18,
                              ),
                        onPressed: _uploadingAvatar ? null : _pickAvatar,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        padding: const EdgeInsets.all(6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Họ tên - editable cho cả sinh viên và giảng viên
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên',
                  prefixIcon: Icon(Icons.person_outlined),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              _readonlyField('Email', user?.email ?? ''),
              // Chỉ hiển thị MSSV và Niên khóa cho sinh viên
              if (!isLecturer) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _mssvController,
                  decoration: const InputDecoration(
                    labelText: 'MSSV',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _academicYearController,
                  decoration: const InputDecoration(
                    labelText: 'Niên khóa',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  textInputAction: TextInputAction.next,
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
              ),
              // Chỉ hiển thị Lớp và Khoa cho sinh viên
              if (!isLecturer) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _classController,
                  decoration: const InputDecoration(
                    labelText: 'Lớp',
                    prefixIcon: Icon(Icons.class_outlined),
                  ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedFaculty,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Khoa',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                  items: AppConstants.facultyOptions
                      .map(
                        (faculty) => DropdownMenuItem<String>(
                          value: faculty,
                          child: Text(faculty, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Vui lòng chọn khoa'
                      : null,
                  onChanged: (value) =>
                      setState(() => _selectedFaculty = value),
                ),
              ],
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Lưu'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _readonlyField(String label, String value) {
    return TextFormField(
      initialValue: value,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey[100],
      ),
    );
  }
}
