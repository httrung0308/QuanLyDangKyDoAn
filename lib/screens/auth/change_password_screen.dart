import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_constants.dart';

/// ChangePasswordScreen: đổi mật khẩu Firebase Auth.
/// Email/password account đổi mật khẩu bằng mật khẩu hiện tại. Google-only
/// account tạo thêm password provider bằng account linking, giữ nguyên UID.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, this.requireCurrentPassword = false});

  final bool requireCurrentPassword;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  bool get _isSettingsMode => widget.requireCurrentPassword;
  bool get _hasPasswordProvider => AuthService.instance.hasPasswordProvider;
  bool get _isCreatingPassword => _isSettingsMode && !_hasPasswordProvider;
  bool get _requiresCurrentPassword => _isSettingsMode && _hasPasswordProvider;

  String get _screenTitle =>
      _isCreatingPassword ? 'Tạo mật khẩu đăng nhập' : 'Đổi mật khẩu';

  String? _validateCurrentPassword(String? value) {
    if (!_requiresCurrentPassword) return null;
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập mật khẩu hiện tại';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Vui lòng nhập mật khẩu mới';
    if (value.length < 6) return 'Mật khẩu tối thiểu 6 ký tự';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'Vui lòng xác nhận mật khẩu';
    if (value != _newPasswordCtrl.text) return 'Mật khẩu xác nhận không khớp';
    return null;
  }

  Future<void> _onChangePassword() async {
    if (!_formKey.currentState!.validate()) return;

    // Lưu references TRƯỚC async gap — tránh context bị invalidate sau await
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final userProvider = context.read<UserProvider>();
    final creatingPassword = _isCreatingPassword;

    setState(() => _isLoading = true);
    try {
      if (creatingPassword) {
        await AuthService.instance.reauthenticateWithGoogle();
        await AuthService.instance.linkPasswordProvider(_newPasswordCtrl.text);
      } else {
        if (_isSettingsMode) {
          await AuthService.instance.reauthenticateWithPassword(
            _currentPasswordCtrl.text,
          );
        }
        await AuthService.instance.updatePassword(_newPasswordCtrl.text);
      }

      final user = userProvider.currentUser;
      if (!_isSettingsMode && user != null) {
        user.mustChangePassword = false;
        await UserService.instance.markPasswordChanged();
        await userProvider.reload();
      }

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            creatingPassword
                ? 'Đã tạo mật khẩu đăng nhập thành công.'
                : 'Đã đổi mật khẩu thành công.',
          ),
          backgroundColor: Colors.green,
        ),
      );
      if (_isSettingsMode) {
        navigator.pop();
      } else {
        // Replace ChangePasswordScreen với Home vì SplashScreen/Login đã dùng pushReplacementNamed.
        navigator.pushReplacementNamed(AppConstants.routeHome);
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(AuthService.getErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final displayName = user?.displayName ?? 'Người dùng';

    return Scaffold(
      appBar: _isSettingsMode ? AppBar(title: Text(_screenTitle)) : null,
      body: Column(
        children: [
          // ── Gradient header ───────────────────────────────────────────────
          _buildHeader(displayName),
          // ── White form area ──────────────────────────────────────────────
          Expanded(
            child: Container(
              color: AppTheme.backgroundColor,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: _buildForm(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String displayName) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryDark, AppTheme.primaryColor],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
          child: Row(
            children: [
              // Logo
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(230),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(10),
                child: Image.asset(
                  'assets/images/huit-logo.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Đổi mật khẩu',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isCreatingPassword
                          ? 'Xin chào $displayName,\nXác thực Google để tạo mật khẩu đăng nhập.'
                          : _isSettingsMode
                          ? 'Xin chào $displayName,\nNhập mật khẩu hiện tại để xác nhận.'
                          : 'Xin chào $displayName,\nVui lòng đổi mật khẩu để tiếp tục.',
                      style: GoogleFonts.inter(
                        color: Colors.white.withAlpha(200),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_requiresCurrentPassword) ...[
                TextFormField(
                  controller: _currentPasswordCtrl,
                  obscureText: _obscureCurrentPassword,
                  validator: _validateCurrentPassword,
                  textInputAction: TextInputAction.next,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu hiện tại',
                    prefixIcon: const Icon(Icons.lock_outline, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureCurrentPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(
                          () => _obscureCurrentPassword =
                              !_obscureCurrentPassword,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              // Mật khẩu mới
              TextFormField(
                controller: _newPasswordCtrl,
                obscureText: _obscureNewPassword,
                validator: _validatePassword,
                textInputAction: TextInputAction.next,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: AppTheme.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Mật khẩu mới',
                  prefixIcon: const Icon(Icons.lock_outline, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNewPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(
                        () => _obscureNewPassword = !_obscureNewPassword,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Xác nhận mật khẩu
              TextFormField(
                controller: _confirmPasswordCtrl,
                obscureText: _obscureConfirmPassword,
                validator: _validateConfirmPassword,
                textInputAction: TextInputAction.done,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: AppTheme.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Xác nhận mật khẩu',
                  prefixIcon: const Icon(Icons.lock_outline, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(
                        () =>
                            _obscureConfirmPassword = !_obscureConfirmPassword,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Hint text
              Text(
                _isCreatingPassword
                    ? 'Bạn sẽ có thể đăng nhập bằng Google hoặc email/mật khẩu này.'
                    : 'Mật khẩu phải có ít nhất 6 ký tự',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 32),

              // Nút đổi mật khẩu
              ElevatedButton(
                onPressed: _isLoading ? null : _onChangePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusMedium,
                    ),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isCreatingPassword ? 'Tạo mật khẩu' : 'Đổi mật khẩu',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
