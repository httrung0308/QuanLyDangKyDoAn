import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../models/message_model.dart';
import '../../providers/user_provider.dart';
import '../common/chat_bubble_widget.dart';

// StatefulWidget: widget có trạng thái nội bộ
// GroupChatTab là tab chat nhóm, cần StatefulWidget vì danh sách tin nhắn
// thay đổi khi người dùng gửi tin mới (cần gọi setState để rebuild UI)
class GroupChatTab extends StatefulWidget {
  final GroupModel group; // thông tin nhóm, dùng để lấy tin nhắn tương ứng

  const GroupChatTab({super.key, required this.group});

  @override
  State<GroupChatTab> createState() => _GroupChatTabState();
}

// _GroupChatTabState: class quản lý trạng thái của GroupChatTab
class _GroupChatTabState extends State<GroupChatTab> {
  final _inputController = TextEditingController();
  // Phase 3: sẽ replace bằng real-time Firestore stream
  late List<MessageModel> _messages;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _messages = []; // Phase 3: load từ Firestore real-time
  }

  // dispose(): gọi khi widget bị xóa khỏi cây widget → giải phóng tài nguyên
  @override
  void dispose() {
    // Giải phóng controller để tránh memory leak
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // _sendMessage: xử lý khi người dùng nhấn gửi tin nhắn
  // Phase 3: sẽ ghi lên Firestore thay vì local state
  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    // Lấy thông tin người dùng hiện tại từ UserProvider
    final currentUser = context.read<UserProvider>().currentUser;
    final newMsg = MessageModel.full(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      groupId: widget.group.id,
      senderId: currentUser?.id ?? '',
      senderName: currentUser?.displayName ?? '',
      senderAvatarUrl: currentUser?.avatarUrl ?? '',
      content: text,
      createdAt: DateTime.now().toIso8601String(),
    );

    // setState(): thông báo Flutter rebuild UI với trạng thái mới
    setState(() {
      // Thêm tin nhắn mới vào cuối danh sách
      _messages.add(newMsg);
      // Xóa nội dung ô nhập sau khi gửi
      _inputController.clear();
    });

    // WidgetsBinding.instance.addPostFrameCallback: chạy code SAU KHI Flutter
    // đã rebuild xong UI (đảm bảo ListView đã cập nhật chiều cao trước khi cuộn)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // hasClients: kiểm tra ScrollController có đang gắn vào widget nào không
      if (_scrollController.hasClients) {
        // animateTo: cuộn mượt đến vị trí chỉ định
        // maxScrollExtent: vị trí cuối cùng của danh sách
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          // Curves.easeOut: animation giảm tốc ở cuối → mượt mà hơn
          curve: Curves.easeOut,
        );
      }
    });
  }

  // build(): tạo giao diện tab chat
  @override
  Widget build(BuildContext context) {
    // Column: xếp vùng hiển thị tin nhắn và thanh nhập liệu theo chiều dọc
    return Column(
      children: [
        // Expanded: vùng tin nhắn chiếm hết không gian còn lại (trừ thanh nhập)
        Expanded(
          child: _messages.isEmpty
              // Hiển thị thông báo khi chưa có tin nhắn nào
              ? Center(
                  child: Text(
                    'Chưa có tin nhắn nào',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                )
              // ListView.builder: hiển thị danh sách tin nhắn hiệu quả
              // Chỉ render các item đang hiển thị trên màn hình
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _messages.length,
                  // itemBuilder: hàm tạo widget cho từng tin nhắn
                  itemBuilder: (context, i) => ChatBubbleWidget(
                    message: _messages[i],
                    isSelf: _messages[i].senderId ==
                        context.read<UserProvider>().currentUser?.id,
                  ),
                ),
        ),
        // Thanh nhập liệu phía dưới
        _buildInputBar(),
      ],
    );
  }

  // _buildInputBar: tạo thanh nhập và gửi tin nhắn ở dưới cùng
  Widget _buildInputBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        // Border chỉ ở phía trên (đường kẻ ngăn cách với vùng tin nhắn)
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
        // boxShadow: bóng đổ lên trên để tạo cảm giác nổi
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 4,
            // Offset(0, -2): bóng đổ lên trên (y âm)
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      // SafeArea(top: false): tránh bị che bởi thanh navigation dưới cùng của điện thoại
      // top: false → chỉ áp dụng safe area cho phía dưới, không áp dụng cho trên
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Expanded: ô nhập chiếm hết không gian, chỉ chừa chỗ cho nút gửi
            Expanded(
              child: TextField(
                controller: _inputController,
                decoration: InputDecoration(
                  hintText: 'Nhập tin nhắn...',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  // OutlineInputBorder: viền bao quanh hình chữ nhật bo góc
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  // enabledBorder: kiểu viền khi ô không được focus
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
                // TextInputAction.send: bàn phím hiển thị nút "Gửi" thay vì "Enter"
                textInputAction: TextInputAction.send,
                // onSubmitted: gọi _sendMessage khi nhấn nút Gửi trên bàn phím
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            // IconButton: nút gửi với icon máy bay giấy
            IconButton(
              onPressed: _sendMessage,
              icon: const Icon(Icons.send),
              color: Theme.of(context).colorScheme.primary,
              // styleFrom: tạo style với nền màu primary rất nhạt
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.primary.withAlpha(20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
