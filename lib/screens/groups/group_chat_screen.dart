import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../models/message_model.dart';
import '../../models/user_model.dart';
import '../../providers/document_provider.dart';
import '../../providers/message_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/common/chat_bubble_widget.dart';

// GroupChatScreen: màn hình trò chuyện nhóm dạng chat bubble
class GroupChatScreen extends StatefulWidget {
  final GroupModel? group;
  final bool embedded;

  const GroupChatScreen({super.key, this.group, this.embedded = false});

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _typingDebouncer = Debouncer(milliseconds: 300);
  bool _isEditing = false;
  MessageModel? _editingMessage;
  String? _loadedGroupId;
  String? _loadedUserId;

  GroupModel get _group => widget.group!;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializeProvider(context.read<UserProvider>().currentUser);
  }

  @override
  void didUpdateWidget(covariant GroupChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.group?.id != widget.group?.id) {
      _loadedGroupId = null;
      _loadedUserId = null;
      _initializeProvider(context.read<UserProvider>().currentUser);
    }
  }

  void _initializeProvider(UserModel? currentUser) {
    final messageProvider = context.read<MessageProvider>();
    if (widget.group == null || currentUser == null) return;
    if (_loadedGroupId == _group.id && _loadedUserId == currentUser.id) return;

    _loadedGroupId = _group.id;
    _loadedUserId = currentUser.id;
    messageProvider.loadMessages(groupId: _group.id, userId: currentUser.id);
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _typingDebouncer.dispose();
    super.dispose();
  }

  void _onTextChanged(String text) {
    final messageProvider = context.read<MessageProvider>();
    if (text.trim().isNotEmpty) {
      messageProvider.setTyping(true);
    }
    _typingDebouncer.run(() {
      messageProvider.setTyping(false);
    });
  }

  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    final userProvider = context.read<UserProvider>();
    final messageProvider = context.read<MessageProvider>();

    if (_isEditing && _editingMessage != null) {
      messageProvider.editMessage(_editingMessage!.id, text);
      _cancelEdit();
    } else {
      messageProvider.sendMessage(
        text,
        senderName: userProvider.currentUser?.displayName ?? '',
        senderAvatarUrl: userProvider.currentUser?.avatarUrl ?? '',
      );
    }

    _inputController.clear();
    messageProvider.setTyping(false);
    _scrollToBottom();
  }

  void _startEdit(MessageModel message) {
    setState(() {
      _isEditing = true;
      _editingMessage = message;
      _inputController.text = message.content;
    });
  }

  void _cancelEdit() {
    setState(() {
      _isEditing = false;
      _editingMessage = null;
      _inputController.clear();
    });
  }

  void _deleteMessage(MessageModel message) {
    final messageProvider = context.read<MessageProvider>();
    messageProvider.deleteMessage(message.id);
  }

  Future<void> _pickAndSendAttachment() async {
    final currentUser = context.read<UserProvider>().currentUser;
    if (currentUser == null) return;
    final documentProvider = context.read<DocumentProvider>();
    final messageProvider = context.read<MessageProvider>();

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'docx',
          'pptx',
          'xls',
          'xlsx',
          'txt',
          'jpg',
          'jpeg',
          'png',
          'zip',
        ],
      );
      if (result == null || result.files.isEmpty) return;

      final filePath = result.files.first.path;
      if (filePath == null) {
        _showSnackBar('Không thể đọc file đã chọn');
        return;
      }

      final document = await documentProvider.uploadFileAndCreateMetadata(
        file: File(filePath),
        groupId: _group.id,
        uploaderId: currentUser.id,
        uploaderName: currentUser.displayName.isNotEmpty
            ? currentUser.displayName
            : currentUser.email,
      );
      if (document == null) {
        _showSnackBar(documentProvider.error ?? 'Upload tài liệu thất bại');
        return;
      }

      await messageProvider.sendAttachmentMessage(
        document,
        senderName: currentUser.displayName,
        senderAvatarUrl: currentUser.avatarUrl,
      );
      _scrollToBottom();
    } catch (e) {
      _showSnackBar('Không thể gửi tài liệu: $e');
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.group == null) {
      return const Center(child: Text('Không tìm thấy thông tin nhóm'));
    }
    final currentUser = context.watch<UserProvider>().currentUser;
    _initializeProvider(currentUser);
    final currentUserId = currentUser?.id;
    final memberAvatarById = {
      for (final member in _group.memberSummaries) member.id: member.avatarUrl,
      if (currentUser != null) currentUser.id: currentUser.avatarUrl,
    };

    final content = Column(
      children: [
        // Typing indicator
        _TypingIndicator(),
        // Messages list
        Expanded(
          child: Consumer<MessageProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading && provider.messages.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (provider.messages.isEmpty) {
                return const Center(child: Text('Chưa có tin nhắn nào'));
              }

              // Filter deleted messages for display but keep them in list for order
              final visibleMessages = provider.messages
                  .where((m) => !m.isDeleted || m.senderId == currentUserId)
                  .toList();

              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: visibleMessages.length,
                itemBuilder: (_, i) {
                  final message = visibleMessages[i];
                  final isSelf = message.senderId == currentUserId;
                  return ChatBubbleWidget(
                    message: message,
                    isSelf: isSelf,
                    avatarUrlOverride: memberAvatarById[message.senderId],
                    onEdit: isSelf && message.isText && !message.isDeleted
                        ? () => _startEdit(message)
                        : null,
                    onDelete: isSelf && !message.isDeleted
                        ? () => _deleteMessage(message)
                        : null,
                  );
                },
              );
            },
          ),
        ),
        // Input bar
        Consumer<DocumentProvider>(
          builder: (context, provider, _) {
            if (!provider.isUploading) return const SizedBox.shrink();
            return LinearProgressIndicator(value: provider.uploadProgress);
          },
        ),
        _buildInputBar(),
      ],
    );
    if (widget.embedded) return content;
    return Scaffold(appBar: AppBar(toolbarHeight: 0), body: content);
  }

  Widget _buildInputBar() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            if (_isEditing)
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: _cancelEdit,
                tooltip: 'Hủy sửa',
              ),
            if (!_isEditing)
              IconButton(
                icon: const Icon(Icons.attach_file),
                onPressed: context.watch<DocumentProvider>().isUploading
                    ? null
                    : _pickAndSendAttachment,
                tooltip: 'Gửi ảnh/file',
              ),
            Expanded(
              child: TextField(
                controller: _inputController,
                decoration: InputDecoration(
                  hintText: _isEditing ? 'Sửa tin nhắn...' : 'Nhập tin nhắn...',
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  isDense: true,
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                onChanged: _onTextChanged,
                maxLines: null,
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _sendMessage,
              icon: Icon(_isEditing ? Icons.check : Icons.send),
              tooltip: _isEditing ? 'Lưu' : 'Gửi',
            ),
          ],
        ),
      ),
    );
  }
}

// _TypingIndicator: hiển thị "đang nhập..." khi có user khác đang gõ
class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<UserProvider>().currentUser?.id;

    return Consumer<MessageProvider>(
      builder: (context, provider, _) {
        final typingNames = provider.typingUsers.keys
            .where((userId) => userId != currentUserId)
            .map((userId) {
              // Try to find sender name from messages
              final message = provider.messages
                  .where((m) => m.senderId == userId)
                  .firstOrNull;
              return message?.senderName ?? 'Ai đó';
            })
            .toList();

        if (typingNames.isEmpty) return const SizedBox.shrink();

        final text = typingNames.length == 1
            ? '${typingNames.first} đang nhập...'
            : '${typingNames.length} người đang nhập...';

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Debouncer: giới hạn tần suất gọi hàm (dùng cho typing indicator)
class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void dispose() => _timer?.cancel();
}
