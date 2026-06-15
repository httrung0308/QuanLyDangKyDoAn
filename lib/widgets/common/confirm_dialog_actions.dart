import 'package:flutter/material.dart';

// ConfirmDialogActions: cặp nút cố định cho dialog xác nhận.
// Luôn đặt nút hủy bên trái và nút hành động chính bên phải.
class ConfirmDialogActions extends StatelessWidget {
  const ConfirmDialogActions({
    super.key,
    required this.confirmText,
    required this.onCancel,
    required this.onConfirm,
    this.cancelText = 'Hủy',
    this.destructive = false,
  });

  final String cancelText;
  final String confirmText;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 12,
      runSpacing: 8,
      children: [
        OutlinedButton(
          onPressed: onCancel,
          child: Text(cancelText, textAlign: TextAlign.center),
        ),
        ElevatedButton(
          onPressed: onConfirm,
          style: destructive
              ? ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white,
                )
              : null,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(confirmText, maxLines: 1, textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }
}
