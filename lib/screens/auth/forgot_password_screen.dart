import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';
import '../../utils/app_constants.dart';

// ForgotPasswordScreen: màn hình quên mật khẩu — nhập email để nhận link đặt lại
// StatefulWidget vì có 2 trạng thái thay đổi: _isLoading và _showResend
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // GlobalKey<FormState>: "chìa khóa" để điều khiển Form và gọi validate()
  final _formKey = GlobalKey<FormState>();
  // TextEditingController: quản lý nội dung ô nhập email
  final _emailController = TextEditingController();

  // _isLoading: true khi đang xử lý gửi email
  bool _isLoading = false;
  // _showResend: true khi đã gửi email thành công, hiển thị nút "Gửi lại"
  bool _showResend = false;

  // @override dispose: giải phóng bộ nhớ khi widget bị xóa khỏi cây
  @override
  void dispose() {
    _emailController.dispose(); // giải phóng controller
    super.dispose();
  }

  // _onSend: gửi email đặt lại mật khẩu qua Firebase Auth
  Future<void> _onSend() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _showResend = false;
    });

    try {
      await AuthService.instance.sendPasswordReset(_emailController.text.trim());

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _showResend = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email đặt lại mật khẩu đã được gửi!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthService.getErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold: khung màn hình với AppBar
    return Scaffold(
      // AppBar: thanh tiêu đề ở trên cùng, tự thêm nút Back để quay lại
      appBar: AppBar(title: const Text('Quên mật khẩu')),
      body: SingleChildScrollView(
        // SingleChildScrollView: cuộn được khi bàn phím hiện lên
        padding: const EdgeInsets.all(AppConstants.paddingStandard),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppConstants.paddingLarge),
              _buildHeader(), // icon ổ khóa + tiêu đề + mô tả
              const SizedBox(height: AppConstants.paddingXLarge),
              _buildEmailField(), // ô nhập email
              const SizedBox(height: AppConstants.paddingLarge),
              _buildSendButton(), // nút "Gửi email"

              // if condition với spread operator ...[]: chỉ hiện nút Gửi lại khi cần
              if (_showResend) ...[
                const SizedBox(height: AppConstants.paddingMedium),
                _buildResendButton(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // _buildHeader: phần header với icon ổ khóa và tiêu đề
  Widget _buildHeader() {
    return Column(
      children: [
        // Container hình tròn chứa icon ổ khóa
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: Colors.orange[50],
            // BoxShape.circle: tạo hình tròn
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.lock_reset_outlined,
            size: AppConstants.iconSizeLarge,
            color: Colors.orange[700],
          ),
        ),
        const SizedBox(height: AppConstants.paddingStandard),
        const Text(
          'Đặt lại mật khẩu',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppConstants.paddingMedium),
        Text(
          'Nhập email để nhận link đặt lại mật khẩu',
          // textAlign.center: căn giữa text nhiều dòng
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
      ],
    );
  }

  // _buildEmailField: ô nhập email với validation
  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      // TextInputAction.done: nút "Done" trên bàn phím
      textInputAction: TextInputAction.done,
      // onFieldSubmitted: callback khi người dùng nhấn Done trên bàn phím
      onFieldSubmitted: (_) => _onSend(),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Vui lòng nhập email';
        if (!value.contains('@')) return 'Email không hợp lệ';
        return null;
      },
      decoration: const InputDecoration(
        labelText: 'Email',
        prefixIcon: Icon(Icons.email_outlined),
      ),
    );
  }

  // _buildSendButton: nút gửi email với loading indicator
  Widget _buildSendButton() {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        // null = nút bị vô hiệu hóa khi đang loading
        onPressed: _isLoading ? null : _onSend,
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text('Gửi email', style: TextStyle(fontSize: 16)),
      ),
    );
  }

  // _buildResendButton: nút "Gửi lại" xuất hiện sau khi đã gửi email lần đầu
  Widget _buildResendButton() {
    return Center(
      child: TextButton(onPressed: _onSend, child: const Text('Gửi lại')),
    );
  }
}
