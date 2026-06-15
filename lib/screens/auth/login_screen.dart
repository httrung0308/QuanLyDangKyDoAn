import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api/api_exception.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/password_field_widget.dart';

/// LoginScreen — đăng nhập với gradient header + card form.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  bool _isBackendNetworkError(DioException error) {
    final appError = error.error;
    return appError is AppException && appError.code == 'NETWORK_ERROR';
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await AuthService.instance.signInWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );
      final profile = await UserService.instance.getMe();
      if (profile == null) {
        await AuthService.instance.signOut();
        _showError('Không tìm thấy hồ sơ người dùng trên backend');
        return;
      }
      if (mounted) {
        final route = profile.isAdmin
            ? AppConstants.routeAdminDashboard
            : profile.isLecturer && profile.mustChangePassword
            ? AppConstants.routeChangePassword
            : AppConstants.routeHome;
        Navigator.pushReplacementNamed(context, route);
      }
    } on FirebaseAuthException catch (e) {
      _showError(AuthService.getErrorMessage(e));
    } on DioException catch (e) {
      if (!_isBackendNetworkError(e)) {
        await AuthService.instance.signOut();
      }
      final error = e.error;
      _showError(
        error is AppException
            ? error.userMessage()
            : 'Không kết nối được backend, vui lòng thử lại',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onGoogleLogin() async {
    setState(() => _isLoading = true);
    try {
      final credential = await AuthService.instance.signInWithGoogle();
      if (credential == null) return;

      final u = credential.user!;
      final email = u.email ?? '';

      final profile = await UserService.instance.getMe();
      if (profile == null && mounted) {
        Navigator.pushNamed(
          context,
          AppConstants.routeRegisterStep1,
          arguments: {
            'isGoogleAuth': 'true',
            'googleEmail': email,
            'googleDisplayName': u.displayName ?? '',
          },
        );
        return;
      }

      if (mounted) {
        Navigator.pushReplacementNamed(context, AppConstants.routeHome);
      }
    } on FirebaseAuthException catch (e) {
      _showError(AuthService.getErrorMessage(e));
    } on DioException catch (e) {
      final error = e.error;
      _showError(
        error is AppException
            ? error.userMessage()
            : 'Không kết nối được backend, vui lòng thử lại',
      );
    } catch (e) {
      _showError('Đăng nhập Google thất bại: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onForgotPassword() =>
      Navigator.pushNamed(context, AppConstants.routeForgotPassword);

  void _onRegister() =>
      Navigator.pushNamed(context, AppConstants.routeRegisterStep1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: Column(
        children: [
          // ── Phần header gradient ─────────────────────────────────────────
          _buildGradientHeader(),
          // ── Phần form trên nền trắng ─────────────────────────────────────
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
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

  Widget _buildGradientHeader() {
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Xin chào!',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    AppConstants.appName,
                    style: GoogleFonts.inter(
                      color: Colors.white.withAlpha(200),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Đăng nhập',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Nhập thông tin tài khoản của bạn',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 28),

          // Email field
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            style: GoogleFonts.inter(fontSize: 15, color: AppTheme.textPrimary),
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Vui lòng nhập email' : null,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined, size: 20),
            ),
          ),
          const SizedBox(height: 16),

          // Password field
          PasswordFieldWidget(
            controller: _passwordController,
            labelText: 'Mật khẩu',
            textInputAction: TextInputAction.done,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Vui lòng nhập mật khẩu';
              if (v.length < 6) return 'Mật khẩu tối thiểu 6 ký tự';
              return null;
            },
          ),

          // Quên mật khẩu — căn phải
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _isLoading ? null : _onForgotPassword,
              child: const Text('Quên mật khẩu?'),
            ),
          ),
          const SizedBox(height: 4),

          // Nút đăng nhập chính
          ElevatedButton(
            onPressed: _isLoading ? null : _onLogin,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text('Đăng nhập'),
          ),
          const SizedBox(height: 16),

          // Divider "hoặc"
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'hoặc',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 16),

          // Nút Google
          OutlinedButton.icon(
            onPressed: _isLoading ? null : _onGoogleLogin,
            icon: const _GoogleIcon(),
            label: const Text('Tiếp tục với Google'),
          ),
          const SizedBox(height: 24),

          // Chưa có tài khoản
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Chưa có tài khoản?',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
              TextButton(
                onPressed: _isLoading ? null : _onRegister,
                child: const Text('Đăng ký ngay'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Google "G" icon đơn giản bằng Text thay vì ảnh.
class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Color(0xFF4285F4),
      ),
    );
  }
}
