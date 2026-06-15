import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

// MessageService: singleton quản lý CRUD tin nhắn trong nhóm chat trên Firestore
class MessageService {
  MessageService._();
  static final MessageService instance = MessageService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // _messagesRef: lấy reference đến subcollection messages của một nhóm
  CollectionReference<Map<String, dynamic>> _messagesRef(String groupId) =>
      _db.collection('groups').doc(groupId).collection('messages');

  // _typingRef: lấy reference đến subcollection typing của một nhóm
  DocumentReference<Map<String, dynamic>> _typingRef(
    String groupId,
    String userId,
  ) => _db.collection('groups').doc(groupId).collection('typing').doc(userId);

  // sendMessage: gửi tin nhắn mới lên Firestore
  Future<String> sendMessage({
    required String groupId,
    required String content,
    required String senderId,
    required String senderName,
    String senderAvatarUrl = '',
    String type = 'text',
    String attachmentName = '',
    String attachmentFileType = '',
    int attachmentSize = 0,
    String documentId = '',
  }) async {
    final ref = _messagesRef(groupId).doc();
    final data = {
      'senderId': senderId,
      'senderName': senderName,
      'senderAvatarUrl': senderAvatarUrl,
      'content': content,
      'type': type,
      if (attachmentName.isNotEmpty) 'attachmentName': attachmentName,
      if (attachmentFileType.isNotEmpty)
        'attachmentFileType': attachmentFileType,
      if (attachmentSize > 0) 'attachmentSize': attachmentSize,
      if (documentId.isNotEmpty) 'documentId': documentId,
      'isDeleted': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
    await ref.set(data);
    return ref.id;
  }

  // getMessagesStream: lắng nghe real-time danh sách tin nhắn của một nhóm
  Stream<List<MessageModel>> getMessagesStream(String groupId) {
    return _messagesRef(
      groupId,
    ).orderBy('createdAt', descending: false).snapshots().map((snapshot) {
      return snapshot.docs
          // Keep local writes visible while serverTimestamp is unresolved.
          .map((doc) => MessageModel.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  // updateMessage: cập nhật nội dung tin nhắn (soft edit)
  Future<void> updateMessage({
    required String groupId,
    required String messageId,
    required String content,
  }) async {
    await _messagesRef(groupId).doc(messageId).update({
      'content': content,
      'editedAt': FieldValue.serverTimestamp(),
    });
  }

  // deleteMessage: xóa tin nhắn (soft delete - chỉ đánh dấu isDeleted)
  Future<void> deleteMessage({
    required String groupId,
    required String messageId,
  }) async {
    await _messagesRef(groupId).doc(messageId).update({
      'isDeleted': true,
      'content': 'Tin nhắn đã bị xóa',
    });
  }

  // setTyping: cập nhật trạng thái đang nhập của user
  Future<void> setTyping({
    required String groupId,
    required String userId,
    required bool isTyping,
  }) async {
    await _typingRef(groupId, userId).set({
      'isTyping': isTyping,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // getTypingStream: lắng nghe real-time danh sách user đang nhập
  Stream<Map<String, bool>> getTypingStream(String groupId) {
    return _db
        .collection('groups')
        .doc(groupId)
        .collection('typing')
        .snapshots()
        .map((snapshot) {
          final Map<String, bool> typingUsers = {};
          for (final doc in snapshot.docs) {
            final data = doc.data();
            if (data['isTyping'] == true) {
              typingUsers[doc.id] = true;
            }
          }
          return typingUsers;
        });
  }

  // clearTyping: xóa trạng thái typing khi user rời khỏi màn hình chat
  Future<void> clearTyping({
    required String groupId,
    required String userId,
  }) async {
    await _typingRef(groupId, userId).delete();
  }
}
