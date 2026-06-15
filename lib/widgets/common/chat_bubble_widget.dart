import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/message_model.dart';
import 'user_avatar_widget.dart';

// StatelessWidget: widget không có trạng thái, chỉ render giao diện dựa trên dữ liệu truyền vào
// ChatBubbleWidget hiển thị một bong bóng tin nhắn trong khung chat nhóm
class ChatBubbleWidget extends StatelessWidget {
  // final: biến không thể gán lại sau khi khởi tạo
  final MessageModel message; // dữ liệu tin nhắn cần hiển thị
  // true nếu tin nhắn này do chính mình gửi (hiển thị bên phải)
  final bool isSelf;
  final VoidCallback? onEdit; // callback sửa tin nhắn
  final VoidCallback? onDelete; // callback xóa tin nhắn
  final String? avatarUrlOverride;

  // Constructor nhận message và isSelf từ bên ngoài (required: bắt buộc phải truyền)
  const ChatBubbleWidget({
    super.key,
    required this.message,
    required this.isSelf,
    this.onEdit,
    this.onDelete,
    this.avatarUrlOverride,
  });

  // build(): Flutter gọi method này để tạo ra cây widget hiển thị lên màn hình
  // BuildContext context: chứa thông tin về vị trí widget trong cây widget
  @override
  Widget build(BuildContext context) {
    // Padding: thêm khoảng cách bên trong (không gian xung quanh nội dung)
    // EdgeInsets.symmetric: padding đều nhau theo chiều ngang và chiều dọc
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      // Row: xếp các widget con theo chiều ngang
      child: Row(
        // Nếu là tin nhắn của mình → căn phải; ngược lại → căn trái
        mainAxisAlignment: isSelf
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        // CrossAxisAlignment.end: căn các widget con về phía cuối theo chiều dọc
        crossAxisAlignment: CrossAxisAlignment.end,
        // Chọn layout row dựa vào isSelf
        children: isSelf ? _selfRow(context) : _otherRow(context),
      ),
    );
  }

  // _selfRow: layout cho tin nhắn của chính mình (chỉ hiện bong bóng, không cần avatar)
  List<Widget> _selfRow(BuildContext context) => [_bubble(context)];

  // _otherRow: layout cho tin nhắn người khác (có avatar + tên + bong bóng)
  List<Widget> _otherRow(BuildContext context) => [
    // Avatar tròn của người gửi, kích thước 32
    UserAvatarWidget(
      avatarUrl: avatarUrlOverride ?? message.senderAvatarUrl,
      displayName: message.senderName,
      size: 32,
    ),
    // SizedBox: tạo khoảng cách ngang 8 pixel giữa avatar và bong bóng
    const SizedBox(width: 8),
    // Column: xếp tên người gửi và bong bóng theo chiều dọc
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text hiển thị tên người gửi với font nhỏ màu xám
        Text(
          message.senderName,
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
        ),
        // Khoảng cách nhỏ giữa tên và bong bóng tin nhắn
        const SizedBox(height: 2),
        // Bong bóng tin nhắn
        _bubble(context),
      ],
    ),
  ];

  // _bubble: tạo ra hình bong bóng chứa nội dung tin nhắn và thời gian
  Widget _bubble(BuildContext context) {
    // Theme.of(context): lấy thông tin theme hiện tại (màu sắc, font...)
    final theme = Theme.of(context);
    // Container: widget hộp có thể tùy chỉnh màu sắc, padding, border, v.v.
    return GestureDetector(
      onLongPress: (isSelf && (onEdit != null || onDelete != null))
          ? () => _showMessageOptions(context)
          : null,
      child: Container(
        // BoxConstraints: giới hạn kích thước widget con
        // maxWidth: chiều rộng tối đa bằng 65% chiều rộng màn hình
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.65,
        ),
        // Padding bên trong bong bóng
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        // BoxDecoration: trang trí bề ngoài Container (màu nền, border, góc bo tròn)
        decoration: BoxDecoration(
          // Tin nhắn của mình dùng màu primary (xanh), của người khác dùng màu xám nhạt
          color: isSelf ? theme.colorScheme.primary : const Color(0xFFEEEEEE),
          // Bo góc tròn: 4 góc khác nhau để tạo hiệu ứng "đuôi" bong bóng chat
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            // Góc dưới trái: nhỏ nếu là tin mình gửi (đuôi bên phải), lớn nếu ngược lại
            bottomLeft: Radius.circular(isSelf ? 16 : 4),
            // Góc dưới phải: nhỏ nếu là tin người khác, lớn nếu là tin mình
            bottomRight: Radius.circular(isSelf ? 4 : 16),
          ),
        ),
        // Column: xếp nội dung tin nhắn và thời gian theo chiều dọc
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildMessageContent(context),
              // Khoảng cách nhỏ giữa nội dung và thời gian
              const SizedBox(height: 4),
              // Text: hiển thị thời gian gửi tin nhắn (định dạng giờ:phút)
              Wrap(
                spacing: 4,
                runSpacing: 0,
                children: [
                  Text(
                    _formatTime(message.createdAt),
                    style: TextStyle(
                      fontSize: 10,
                      // withAlpha(180): màu trắng với độ mờ, tạo hiệu ứng mờ hơn nội dung
                      color: isSelf
                          ? Colors.white.withAlpha(180)
                          : Colors.grey[500],
                    ),
                  ),
                  if (message.isEdited)
                    Text(
                      '(sửa)',
                      style: TextStyle(
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                        color: isSelf
                            ? Colors.white.withAlpha(180)
                            : Colors.grey[500],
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

  void _showMessageOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onEdit != null)
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Sửa tin nhắn'),
                onTap: () {
                  Navigator.pop(context);
                  onEdit!();
                },
              ),
            if (onDelete != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text(
                  'Xóa tin nhắn',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onDelete!();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context) {
    if (message.isDeleted || message.isText) {
      return Text(
        message.content,
        style: TextStyle(
          color: isSelf ? Colors.white : Colors.black87,
          fontSize: 14,
        ),
        softWrap: true,
      );
    }

    if (message.isImage) {
      return InkWell(
        onTap: _openAttachment,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            message.content,
            fit: BoxFit.cover,
            width: 220,
            height: 160,
            errorBuilder: (_, __, ___) => _fileFallback(),
          ),
        ),
      );
    }

    return InkWell(
      onTap: _openAttachment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _attachmentIcon(),
            color: isSelf ? Colors.white : Colors.blueGrey[700],
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              message.attachmentDisplayName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSelf ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fileFallback() {
    return Container(
      width: 220,
      height: 120,
      alignment: Alignment.center,
      child: Icon(
        _attachmentIcon(),
        color: isSelf ? Colors.white : Colors.blueGrey[700],
      ),
    );
  }

  IconData _attachmentIcon() {
    switch (message.attachmentFileType) {
      case 'pdf':
        return Icons.picture_as_pdf_outlined;
      case 'pptx':
        return Icons.slideshow_outlined;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart_outlined;
      case 'txt':
        return Icons.notes_outlined;
      case 'zip':
        return Icons.archive_outlined;
      case 'docx':
        return Icons.description_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  Future<void> _openAttachment() async {
    final uri = Uri.tryParse(message.content);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  // _formatTime: chuyển đổi chuỗi ISO 8601 thành định dạng "HH:mm" để hiển thị
  // Ví dụ: "2025-02-10T14:30:00" → "14:30"
  String _formatTime(String iso) {
    // Trả về rỗng nếu chuỗi rỗng
    if (iso.isEmpty) return '';
    try {
      // DateTime.parse: phân tích chuỗi ISO thành đối tượng DateTime
      final dt = DateTime.parse(iso);
      // padLeft(2, '0'): đảm bảo số có 2 chữ số, ví dụ: 9 → "09"
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) {
      // Nếu parse thất bại, trả về chuỗi gốc
      return iso;
    }
  }
}
