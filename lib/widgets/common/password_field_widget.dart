import 'package:flutter/material.dart';

// StatefulWidget: widget có trạng thái nội bộ, UI thay đổi được
// PasswordFieldWidget là ô nhập mật khẩu với nút ẩn/hiện mật khẩu
// Cần StatefulWidget vì trạng thái _obscure (ẩn/hiện) thay đổi khi nhấn nút
class PasswordFieldWidget extends StatefulWidget {
  const PasswordFieldWidget({
    super.key,
    required this.controller,
    this.labelText = 'Mật khẩu',
    this.validator,
    this.textInputAction = TextInputAction.done,
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  // TextEditingController: đối tượng quản lý nội dung và con trỏ của TextField
  // Được tạo bên ngoài và truyền vào (pattern "controller" phổ biến trong Flutter)
  final TextEditingController controller;
  final String labelText; // nhãn hiển thị trên ô nhập liệu
  // String? Function(String?)?: kiểu hàm validator cho Form
  // Nhận vào String? (giá trị nhập), trả về String? (thông báo lỗi, null nếu hợp lệ)
  final String? Function(String?)? validator;
  // TextInputAction: hành động của nút "Done/Next/Send" trên bàn phím ảo
  final TextInputAction textInputAction;
  final AutovalidateMode autovalidateMode;

  // createState(): bắt buộc override trong StatefulWidget
  // Trả về đối tượng State quản lý trạng thái của widget này
  @override
  State<PasswordFieldWidget> createState() => _PasswordFieldWidgetState();
}

// _PasswordFieldWidgetState: class quản lý trạng thái của PasswordFieldWidget
// Tiền tố _ (gạch dưới): private trong Dart, chỉ dùng trong file này
class _PasswordFieldWidgetState extends State<PasswordFieldWidget> {
  // _obscure: trạng thái ẩn/hiện mật khẩu; true = ẩn (hiện dấu ***), false = hiện rõ
  bool _obscure = true;

  // build(): tạo ra giao diện ô nhập mật khẩu
  @override
  Widget build(BuildContext context) {
    // TextFormField: ô nhập liệu tích hợp với Form để validate
    // (khác TextField: TextFormField hỗ trợ validator và Form.validate())
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscure,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      // InputDecoration: tùy chỉnh giao diện ô nhập liệu (nhãn, icon, viền...)
      decoration: InputDecoration(
        labelText: widget.labelText,
        // prefixIcon: icon hiển thị bên trái ô nhập (icon khóa)
        prefixIcon: const Icon(Icons.lock_outline),
        // suffixIcon: widget bên phải ô nhập (nút ẩn/hiện mật khẩu)
        suffixIcon: IconButton(
          icon: Icon(
            // Thay đổi icon theo trạng thái _obscure
            _obscure
                ? Icons.visibility_off_outlined // icon mắt gạch (đang ẩn)
                : Icons.visibility_outlined,    // icon mắt bình thường (đang hiện)
          ),
          // setState(): báo Flutter cập nhật lại UI khi trạng thái thay đổi
          // _obscure = !_obscure: đảo ngược giá trị boolean
          onPressed: () => setState(() => _obscure = !_obscure),
          tooltip: _obscure ? 'Hiển thị mật khẩu' : 'Ẩn mật khẩu',
        ),
      ),
    );
  }
}
