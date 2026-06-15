import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../providers/user_provider.dart';
import '../../models/student_card_data.dart';
import '../../utils/app_constants.dart';

// RegisterStep3Screen: bước 3 — xác nhận thông tin OCR và hoàn tất đăng ký
class RegisterStep3Screen extends StatefulWidget {
  final Map<String, String> registrationData;

  const RegisterStep3Screen({super.key, this.registrationData = const {}});

  @override
  State<RegisterStep3Screen> createState() => _RegisterStep3ScreenState();
}

class _RegisterStep3ScreenState extends State<RegisterStep3Screen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _mssvController = TextEditingController();
  // _dobController: chứa chuỗi ngày sinh định dạng dd/MM/yyyy
  final _dobController = TextEditingController();
  final _academicYearController = TextEditingController();

  // _selectedFaculty: giá trị dropdown khoa, null = chưa chọn
  String? _selectedFaculty;
  bool _isLoading = false;
  String? _cardImagePath; // đường dẫn ảnh thẻ từ bước 2 (null nếu nhập tay)

  @override
  void initState() {
    super.initState();
    final data = widget.registrationData;
    final cardData = StudentCardData.fromArgumentMap(data);

    // Ưu tiên dữ liệu OCR; fallback sang displayName từ bước 1
    _fullNameController.text = cardData.name.isNotEmpty
        ? cardData.name
        : (data['displayName'] ?? '');
    _mssvController.text = cardData.mssv;
    _dobController.text = cardData.dateOfBirth;
    _academicYearController.text = cardData.academicYear;
    _selectedFaculty = _matchFaculty(cardData.faculty);
    _cardImagePath = cardData.imagePath;
  }

  // _matchFaculty: tìm khoa khớp nhất với giá trị "Ngành:" từ OCR trong dropdown list
  String? _matchFaculty(String ocrFaculty) {
    if (ocrFaculty.isEmpty) return null;
    final lower = ocrFaculty.toLowerCase();
    // Khớp chính xác
    if (AppConstants.facultyOptions.contains(ocrFaculty)) return ocrFaculty;
    // Khớp một phần: tìm mục nào trong list chứa chuỗi OCR (bỏ "Khoa ")
    for (final f in AppConstants.facultyOptions) {
      final fLower = f.toLowerCase().replaceFirst('khoa ', '');
      if (fLower.contains(lower) || lower.contains(fLower)) return f;
    }
    return null;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _mssvController.dispose();
    _dobController.dispose();
    _academicYearController.dispose();
    super.dispose();
  }

  // _selectDate: mở date picker, dùng giá trị OCR làm ngày khởi tạo nếu có
  Future<void> _selectDate() async {
    // Parse dd/MM/yyyy từ controller để làm initial date
    DateTime initialDate = DateTime(2000);
    final existing = _dobController.text.trim();
    if (existing.isNotEmpty) {
      final parts = existing.split('/');
      if (parts.length == 3) {
        final parsed = DateTime.tryParse(
          '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}',
        );
        if (parsed != null) initialDate = parsed;
      }
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      final day = picked.day.toString().padLeft(2, '0');
      final month = picked.month.toString().padLeft(2, '0');
      setState(() => _dobController.text = '$day/$month/${picked.year}');
    }
  }

  Future<void> _onFinish() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // Đặt cờ đang đăng ký để UserProvider không sign out khi auth state change fire
    UserProvider.setRegistering(true);

    final isGoogleAuth = widget.registrationData['isGoogleAuth'] == 'true';
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final userProvider = context.read<UserProvider>();
    try {
      final email = widget.registrationData['email'] ?? '';
      final phone = widget.registrationData['phone'] ?? '';
      final className = widget.registrationData['className'] ?? '';
      final displayName = _fullNameController.text.trim();

      if (isGoogleAuth) {
        // Google user đã xác thực rồi, lấy uid từ Firebase Auth hiện tại
        final googleUser = FirebaseAuth.instance.currentUser;
        if (googleUser == null) {
          throw Exception(
            'Phiên đăng nhập Google đã hết hạn. Vui lòng thử lại.',
          );
        }
      } else {
        final password = widget.registrationData['password'] ?? '';
        await AuthService.instance.registerWithEmail(email, password);
      }

      await AuthService.instance.registerStudentOnBackend(
        mssv: _mssvController.text.trim(),
        displayName: displayName,
        phone: phone,
        className: className,
        dateOfBirth: _dobController.text.trim(),
        faculty: _selectedFaculty ?? '',
        academicYear: _academicYearController.text.trim(),
      );
      await userProvider.reload();

      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Đăng ký thành công!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
      navigator.pushNamedAndRemoveUntil(
        AppConstants.routeHome,
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'email-already-in-use') {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Email đã được đăng ký. Vui lòng đăng nhập để tiếp tục.',
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Đăng nhập',
              textColor: Colors.white,
              onPressed: () {
                FirebaseAuth.instance.signOut();
                navigator.pushNamedAndRemoveUntil(
                  AppConstants.routeLogin,
                  (route) => false,
                );
              },
            ),
          ),
        );
        return;
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(AuthService.getErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      // Phân loại lỗi để hiển thị thông báo phù hợp
      var message = switch (e.toString()) {
        final s when s.contains('network') =>
          'Lỗi kết nối mạng. Vui lòng kiểm tra Internet.',
        final s when s.contains('timeout') =>
          'Kết nối bị chậm, vui lòng thử lại.',
        final s when s.contains('MSSV_ALREADY_EXISTS') =>
          'MSSV đã được đăng ký.',
        final s when s.contains('ROLE_CONFLICT') =>
          'Tài khoản đã có vai trò khác.',
        final s when s.contains('USER_NOT_FOUND') =>
          'Không tìm thấy hồ sơ người dùng.',
        _ => 'Đã xảy ra lỗi: ${e.toString().split('\n').first}',
      };
      if (!isGoogleAuth) {
        try {
          await FirebaseAuth.instance.currentUser?.delete();
        } catch (_) {
          await FirebaseAuth.instance.signOut();
          message =
              '$message Tài khoản Firebase đã được tạo nhưng chưa lưu được hồ sơ. '
              'Vui lòng đăng nhập lại để hoàn tất đăng ký hoặc liên hệ quản trị viên.';
        }
      } else {
        await FirebaseAuth.instance.signOut();
        message =
            '$message Hồ sơ backend chưa được tạo. Vui lòng đăng nhập Google lại để hoàn tất đăng ký.';
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      // LUÔN reset cờ đăng ký khi kết thúc
      UserProvider.setRegistering(false);
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xác nhận thông tin'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.paddingStandard),
            child: Center(
              child: Text(
                'Bước 3/3',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const LinearProgressIndicator(value: 1.0),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.paddingStandard),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppConstants.paddingMedium),
                    _buildCardImagePlaceholder(),
                    const SizedBox(height: AppConstants.paddingStandard),
                    const Divider(),
                    const SizedBox(height: AppConstants.paddingMedium),
                    _buildInfoNote(),
                    const SizedBox(height: AppConstants.paddingStandard),
                    _buildFullNameField(),
                    const SizedBox(height: AppConstants.paddingStandard),
                    _buildMssvField(),
                    const SizedBox(height: AppConstants.paddingStandard),
                    _buildDobField(),
                    const SizedBox(height: AppConstants.paddingStandard),
                    _buildFacultyField(),
                    const SizedBox(height: AppConstants.paddingStandard),
                    _buildAcademicYearField(),
                    const SizedBox(height: AppConstants.paddingLarge),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _onFinish,
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Hoàn tất đăng ký',
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.paddingLarge),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullNameField() {
    return TextFormField(
      controller: _fullNameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Vui lòng nhập họ và tên';
        }
        return null;
      },
      decoration: const InputDecoration(
        labelText: 'Họ và tên',
        prefixIcon: Icon(Icons.person_outline),
      ),
    );
  }

  // MSSV: đúng 10 chữ số
  Widget _buildMssvField() {
    return TextFormField(
      controller: _mssvController,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) {
        if (value == null || value.trim().isEmpty) return 'Vui lòng nhập MSSV';
        if (!RegExp(r'^\d{10}$').hasMatch(value.trim())) {
          return 'MSSV phải có đúng 10 chữ số';
        }
        return null;
      },
      decoration: const InputDecoration(
        labelText: 'MSSV',
        prefixIcon: Icon(Icons.badge_outlined),
      ),
    );
  }

  // Ngày sinh: readonly, mở date picker khi tap
  Widget _buildDobField() {
    return TextFormField(
      controller: _dobController,
      readOnly: true,
      onTap: _selectDate,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Vui lòng chọn ngày sinh';
        }
        return null;
      },
      decoration: const InputDecoration(
        labelText: 'Ngày sinh',
        prefixIcon: Icon(Icons.calendar_today_outlined),
        suffixIcon: Icon(Icons.arrow_drop_down),
      ),
    );
  }

  // Khoa: custom FormField + bottom sheet thay vì native dropdown
  // Cho phép kiểm soát kích thước, animation và giao diện popup
  Widget _buildFacultyField() {
    return FormField<String>(
      initialValue: _selectedFaculty,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Vui lòng chọn khoa';
        return null;
      },
      builder: (state) {
        return InkWell(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
          onTap: () => _showFacultyPicker(state),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Khoa',
              prefixIcon: const Icon(Icons.school_outlined),
              suffixIcon: const Icon(Icons.arrow_drop_down),
              errorText: state.errorText,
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

  // _showFacultyPicker: hiện bottom sheet với danh sách khoa
  Future<void> _showFacultyPicker(FormFieldState<String> state) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _FacultyPickerSheet(currentSelection: state.value),
    );
    if (selected != null && mounted) {
      state.didChange(
        selected,
      ); // cập nhật FormField state để trigger validation
      _selectedFaculty = selected;
    }
  }

  // Niên khóa: định dạng "YYYY - YYYY", năm sau phải lớn hơn năm trước
  Widget _buildAcademicYearField() {
    return TextFormField(
      controller: _academicYearController,
      textInputAction: TextInputAction.done,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Vui lòng nhập niên khóa';
        }
        final regex = RegExp(r'^(\d{4}) - (\d{4})$');
        final match = regex.firstMatch(value.trim());
        if (match == null) return 'Niên khóa không hợp lệ (VD: 2023 - 2027)';
        final startYear = int.parse(match.group(1)!);
        final endYear = int.parse(match.group(2)!);
        if (endYear <= startYear) {
          return 'Năm kết thúc phải lớn hơn năm bắt đầu';
        }
        return null;
      },
      decoration: const InputDecoration(
        labelText: 'Niên khóa',
        hintText: 'VD: 2023 - 2027',
        prefixIcon: Icon(Icons.date_range_outlined),
      ),
    );
  }

  Widget _buildCardImagePlaceholder() {
    // Chỉ hiển thị ảnh thực nếu có đường dẫn hợp lệ (không null và không rỗng)
    // Khi user chọn nhập thủ công ở bước 2, imagePath là chuỗi rỗng chứ không phải null
    if (_cardImagePath != null && _cardImagePath!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        child: Stack(
          children: [
            Image.file(
              File(_cardImagePath!),
              width: double.infinity,
              height: 180,
              fit: BoxFit.cover,
            ),
            // Nút sửa ảnh — quay lại bước 2
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Sửa ảnh',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: 130,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.credit_card_outlined,
            size: AppConstants.iconSizeLarge,
            color: Colors.grey[500],
          ),
          const SizedBox(height: AppConstants.paddingSmall),
          Text(
            'Ảnh thẻ sinh viên',
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoNote() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: Colors.blue[700]),
          const SizedBox(width: AppConstants.paddingMedium),
          Expanded(
            child: Text(
              'Thông tin được tự động trích xuất từ thẻ SV. Kiểm tra và chỉnh sửa nếu cần.',
              style: TextStyle(color: Colors.blue[800], fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// _FacultyPickerSheet: bottom sheet hiển thị danh sách khoa
// Tách thành widget riêng để giữ RegisterStep3Screen gọn
class _FacultyPickerSheet extends StatelessWidget {
  final String? currentSelection;

  const _FacultyPickerSheet({this.currentSelection});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Giới hạn chiều cao ~45% màn hình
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
          // Drag handle — dấu hiệu sheet có thể kéo xuống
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
