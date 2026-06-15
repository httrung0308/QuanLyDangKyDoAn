import 'dart:async';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import '../models/document_model.dart';
import '../models/message_model.dart';
import '../services/message_service.dart';

// MessageProvider: quản lý trạng thái tin nhắn trong nhóm chat
class MessageProvider extends ChangeNotifier {
  final MessageService _service = MessageService.instance;

  List<MessageModel> _messages = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<List<MessageModel>>? _messagesSubscription;
  Map<String, bool> _typingUsers = {};

  String? _currentGroupId;
  String? _currentUserId;

  List<MessageModel> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, bool> get typingUsers => Map.unmodifiable(_typingUsers);
  String? get currentGroupId => _currentGroupId;
  String? get currentUserId => _currentUserId;

  void _notifyStateChanged() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return;
    }
    notifyListeners();
  }

  // loadMessages: đăng ký lắng nghe real-time tin nhắn từ Firestore
  void loadMessages({required String groupId, required String userId}) {
    if (groupId.isEmpty || userId.isEmpty) return;
    if (_currentGroupId == groupId &&
        _currentUserId == userId &&
        _messagesSubscription != null) {
      return;
    }

    _currentGroupId = groupId;
    _currentUserId = userId;
    _messages = [];
    _error = null;
    _isLoading = true;
    _notifyStateChanged();

    // Hủy subscription cũ nếu có
    _messagesSubscription?.cancel();

    _messagesSubscription = _service
        .getMessagesStream(groupId)
        .listen(
          (messages) {
            _messages = messages;
            _isLoading = false;
            _error = null;
            _notifyStateChanged();
          },
          onError: (e) {
            _error = 'Không thể tải tin nhắn';
            _isLoading = false;
            _notifyStateChanged();
          },
        );
  }

  // sendMessage: gửi tin nhắn mới
  Future<void> sendMessage(
    String content, {
    String? senderName,
    String? senderAvatarUrl,
  }) async {
    if (_currentGroupId == null || _currentUserId == null) return;
    if (content.trim().isEmpty) return;

    try {
      await _service.sendMessage(
        groupId: _currentGroupId!,
        content: content.trim(),
        senderId: _currentUserId!,
        senderName: senderName ?? '', // caller should set in provider context
        senderAvatarUrl: senderAvatarUrl ?? '',
      );
      // Tin nhắn sẽ tự động cập nhật qua stream
    } catch (e) {
      _error = 'Không thể gửi tin nhắn';
      _notifyStateChanged();
    }
  }

  Future<void> sendAttachmentMessage(
    DocumentModel document, {
    required String senderName,
    String senderAvatarUrl = '',
  }) async {
    if (_currentGroupId == null || _currentUserId == null) return;
    final isImage = ['jpg', 'jpeg', 'png'].contains(document.extension);

    try {
      await _service.sendMessage(
        groupId: _currentGroupId!,
        content: document.url,
        senderId: _currentUserId!,
        senderName: senderName,
        senderAvatarUrl: senderAvatarUrl,
        type: isImage ? 'image' : 'file',
        attachmentName: document.name,
        attachmentFileType: document.fileType,
        attachmentSize: document.size,
        documentId: document.id,
      );
    } catch (e) {
      _error = 'Không thể gửi tài liệu';
      _notifyStateChanged();
    }
  }

  // editMessage: chỉnh sửa tin nhắn (chỉ sender mới được sửa)
  Future<void> editMessage(String messageId, String content) async {
    if (_currentGroupId == null) return;
    if (content.trim().isEmpty) return;

    try {
      await _service.updateMessage(
        groupId: _currentGroupId!,
        messageId: messageId,
        content: content.trim(),
      );
    } catch (e) {
      _error = 'Không thể chỉnh sửa tin nhắn';
      _notifyStateChanged();
    }
  }

  // deleteMessage: xóa tin nhắn (soft delete)
  Future<void> deleteMessage(String messageId) async {
    if (_currentGroupId == null) return;

    try {
      await _service.deleteMessage(
        groupId: _currentGroupId!,
        messageId: messageId,
      );
    } catch (e) {
      _error = 'Không thể xóa tin nhắn';
      _notifyStateChanged();
    }
  }

  // setTyping: cập nhật trạng thái đang nhập
  Future<void> setTyping(bool isTyping) async {
    if (_currentGroupId == null || _currentUserId == null) return;

    try {
      await _service.setTyping(
        groupId: _currentGroupId!,
        userId: _currentUserId!,
        isTyping: isTyping,
      );
    } catch (e) {
      // Silently fail - typing indicator không quan trọng
    }
  }

  // clearTyping: xóa trạng thái typing khi rời màn hình
  Future<void> clearTyping() async {
    if (_currentGroupId == null || _currentUserId == null) return;

    try {
      await _service.clearTyping(
        groupId: _currentGroupId!,
        userId: _currentUserId!,
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    clearTyping();
    super.dispose();
  }
}
