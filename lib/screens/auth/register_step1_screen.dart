import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/user_service.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/password_field_widget.dart';

// _UpperCaseTextFormatter: InputFormatter tự động chuyển ký tự sang chữ in hoa
class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

// RegisterStep1Screen: bước 1 — nhập thông tin tài khoản cơ bản
class RegisterStep1Screen extends StatefulWidget {
  const RegisterStep1Screen({super.key});

  @override
  State<RegisterStep1Screen> createState() => _RegisterStep1ScreenState();
}

class _RegisterStep1ScreenState extends State<RegisterStep1Screen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _classController = TextEditingController();

  // FocusNodes dùng để detect khi user rời khỏi từng ô (focus lost → validate)
  late final _emailFocus = FocusNode();
  late final _phoneFocus = FocusNode();
  late final _classFocus = FocusNode();

  // _touched: các ô mà user đã rời đi — chỉ những ô này mới validate tự động
  final _touched = <FocusNode>{};

  // _isGoogleAuth: true khi đăng ký qua Google (email readonly, không có mật khẩu)
  bool _isGoogleAuth = false;
  bool _argsLoaded = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(() => _onBlur(_emailFocus));
    _phoneFocus.addListener(() => _onBlur(_phoneFocus));
    _classFocus.addListener(() => _onBlur(_classFocus));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsLoaded) {
      _argsLoaded = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map) {
        if (args['isGoogleAuth'] == 'true') {
          _isGoogleAuth = true;
          _emailController.text = (args['googleEmail'] ?? '').toString();
        }
      }
    }
  }

  // _onBlur: đánh dấu ô là touched khi mất focus
  void _onBlur(FocusNode node) {
    if (!node.hasFocus) setState(() => _touched.add(node));
  }

  // _mode: trả về autovalidateMode dựa trên trạng thái touched
  AutovalidateMode _mode(FocusNode node) => _touched.contains(node)
      ? AutovalidateMode.onUserInteraction
      : AutovalidateMode.disabled;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _classController.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _classFocus.dispose();
    super.dispose();
  }

  void _onNext() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    bool exists = false;
    if (!_isGoogleAuth) {
      // Email/password signup has no authenticated backend session yet, so keep
      // this as a best-effort Firestore pre-check and let Firebase Auth be final.
      try {
        exists = await UserService.instance.emailExists(email);
      } catch (e) {
        debugPrint('[RegisterStep1] emailExists error (ignored): $e');
      }
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isGoogleAuth
                ? 'Email này đã được đăng ký. Vui lòng đăng nhập bằng Google.'
                : 'Email này đã được đăng ký. Vui lòng đăng nhập hoặc sử dụng email khác.',
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    if (!mounted) return;
    Navigator.pushNamed(
      context,
      AppConstants.routeRegisterStep2,
      arguments: {
        'email': email,
        if (!_isGoogleAuth) 'password': _passwordController.text,
        'phone': _phoneController.text.trim(),
        'className': _classController.text.trim(),
        if (_isGoogleAuth) 'isGoogleAuth': 'true',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đăng ký'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.paddingStandard),
            child: Center(
              child: Text(
                'Bước 1/3',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const LinearProgressIndicator(value: 0.33),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.paddingStandard),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppConstants.paddingMedium),
                    Center(
                      child: Image.asset(
                        'assets/images/huit-logo.png',
                        width: 72,
                        height: 72,
                      ),
                    ),
                    const SizedBox(height: AppConstants.paddingMedium),
                    _buildEmailField(),
                    const SizedBox(height: AppConstants.paddingStandard),
                    // Ẩn mật khẩu khi đăng ký qua Google (đã xác thực bằng Google)
                    if (!_isGoogleAuth) ...[
                      // Mật khẩu: validate ngay khi gõ (onUserInteraction)
                      PasswordFieldWidget(
                        controller: _passwordController,
                        labelText: 'Mật khẩu',
                        textInputAction: TextInputAction.next,
                        validator: _validatePassword,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),
                      const SizedBox(height: AppConstants.paddingStandard),
                      // Xác nhận mật khẩu: tương tự ô mật khẩu
                      PasswordFieldWidget(
                        controller: _confirmPasswordController,
                        labelText: 'Xác nhận mật khẩu',
                        textInputAction: TextInputAction.next,
                        validator: _validateConfirmPassword,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),
                      const SizedBox(height: AppConstants.paddingStandard),
                    ],
                    _buildPhoneField(),
                    const SizedBox(height: AppConstants.paddingStandard),
                    _buildClassField(),
                    const SizedBox(height: AppConstants.paddingLarge),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _onNext,
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Tiếp theo',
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

  // Email: validate sau khi user rời ô (focus lost); readonly nếu đăng ký qua Google
  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      focusNode: _isGoogleAuth ? null : _emailFocus,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      readOnly: _isGoogleAuth,
      autovalidateMode: _isGoogleAuth
          ? AutovalidateMode.disabled
          : _mode(_emailFocus),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Vui lòng nhập email';
        final emailRegex = RegExp(
          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
        );
        if (!emailRegex.hasMatch(value.trim())) return 'Email không hợp lệ';
        return null;
      },
      decoration: InputDecoration(
        labelText: 'Email',
        prefixIcon: const Icon(Icons.email_outlined),
        // Hiển thị icon khóa khi email được điền sẵn từ Google
        suffixIcon: _isGoogleAuth
            ? const Icon(Icons.lock_outline, size: 18, color: Colors.grey)
            : null,
        filled: _isGoogleAuth,
        fillColor: _isGoogleAuth ? Colors.grey[100] : null,
      ),
    );
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Vui lòng nhập mật khẩu';
    if (value.length < 6) return 'Mật khẩu tối thiểu 6 ký tự';
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Mật khẩu phải có ít nhất 1 chữ in hoa';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Mật khẩu phải có ít nhất 1 chữ số';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'Vui lòng xác nhận mật khẩu';
    if (value != _passwordController.text) return 'Mật khẩu không khớp';
    return null;
  }

  // Số điện thoại: validate sau khi user rời ô
  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      focusNode: _phoneFocus,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      autovalidateMode: _mode(_phoneFocus),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Vui lòng nhập số điện thoại';
        }
        if (!RegExp(r'^0\d{9}$').hasMatch(value.trim())) {
          return 'Số điện thoại không hợp lệ';
        }
        return null;
      },
      decoration: const InputDecoration(
        labelText: 'Số điện thoại',
        prefixIcon: Icon(Icons.phone_outlined),
      ),
    );
  }

  // Lớp danh nghĩa: validate sau khi user rời ô
  Widget _buildClassField() {
    return TextFormField(
      controller: _classController,
      focusNode: _classFocus,
      textInputAction: TextInputAction.done,
      inputFormatters: [_UpperCaseTextFormatter()],
      autovalidateMode: _mode(_classFocus),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Vui lòng nhập lớp danh nghĩa';
        }
        if (!RegExp(r'^\d{2}').hasMatch(value.trim())) {
          return 'Lớp danh nghĩa không hợp lệ';
        }
        return null;
      },
      decoration: const InputDecoration(
        labelText: 'Lớp danh nghĩa',
        prefixIcon: Icon(Icons.class_outlined),
      ),
    );
  }
}
