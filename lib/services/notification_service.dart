import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/api/paging.dart';
import '../models/notification_model.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String _collection = 'notifications';

  // ─── Runtime methods (REST default; Firestore legacy below for optional paths) ─

  Future<PageResponse<NotificationModel>> getNotifications(
    String userId, {
    int page = 0,
    int size = 20,
  }) => getNotificationsRest(userId, page: page, size: size);

  Future<void> markAsRead(String userId, String notificationId) =>
      markAsReadRest(notificationId);

  Future<void> markAllAsRead(
    String userId,
    List<NotificationModel> notifications,
  ) => markAllAsReadRest(userId);

  Future<void> deleteNotification(String userId, String notificationId) =>
      deleteNotificationRest(userId, notificationId);

  Future<int> getUnreadCount(String userId) => getUnreadCountRest(userId);

  Future<void> saveFcmToken(String userId, String token) {
    throw UnsupportedError(
      'FCM tokens must be saved through UserService.updateFcmToken.',
    );
  }

  // ─── Firestore legacy methods (quarantine; not demo runtime) ───────

  Future<void> sendNotificationInFirestore({
    required String userId,
    required String title,
    required String body,
    String type = 'system',
    String referenceId = '',
  }) async {
    if (userId.isEmpty) return;
    final docRef = FirebaseFirestore.instance
        .collection(_collection)
        .doc(userId)
        .collection('items')
        .doc();
    await docRef.set({
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'referenceId': referenceId,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> sendNotificationToManyInFirestore({
    required List<String> userIds,
    required String title,
    required String body,
    String type = 'system',
    String referenceId = '',
  }) async {
    if (userIds.isEmpty) return;
    final batch = FirebaseFirestore.instance.batch();
    final now = FieldValue.serverTimestamp();

    for (final userId in userIds) {
      final docRef = FirebaseFirestore.instance
          .collection(_collection)
          .doc(userId)
          .collection('items')
          .doc();
      batch.set(docRef, {
        'userId': userId,
        'title': title,
        'body': body,
        'type': type,
        'referenceId': referenceId,
        'isRead': false,
        'createdAt': now,
      });
    }
    await batch.commit();
  }

  Stream<List<NotificationModel>> getNotificationsStreamFromFirestore(
    String userId,
  ) {
    if (userId.isEmpty) return Stream.value([]);
    return FirebaseFirestore.instance
        .collection(_collection)
        .doc(userId)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => NotificationModel.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> markAsReadInFirestore(
    String userId,
    String notificationId,
  ) async {
    if (userId.isEmpty || notificationId.isEmpty) return;
    await FirebaseFirestore.instance
        .collection(_collection)
        .doc(userId)
        .collection('items')
        .doc(notificationId)
        .update({'isRead': true, 'readAt': FieldValue.serverTimestamp()});
  }

  Future<void> markAllAsReadInFirestore(
    String userId,
    List<NotificationModel> notifications,
  ) async {
    if (userId.isEmpty) return;
    final batch = FirebaseFirestore.instance.batch();
    final now = FieldValue.serverTimestamp();
    for (final n in notifications) {
      if (n.isRead) continue;
      final doc = FirebaseFirestore.instance
          .collection(_collection)
          .doc(userId)
          .collection('items')
          .doc(n.id);
      batch.update(doc, {'isRead': true, 'readAt': now});
    }
    await batch.commit();
  }

  Future<void> deleteNotificationInFirestore(
    String userId,
    String notificationId,
  ) async {
    if (userId.isEmpty || notificationId.isEmpty) return;
    await FirebaseFirestore.instance
        .collection(_collection)
        .doc(userId)
        .collection('items')
        .doc(notificationId)
        .delete();
  }

  Future<void> saveFcmTokenInFirestore(String userId, String token) async {
    if (userId.isEmpty || token.isEmpty) return;
    await FirebaseFirestore.instance.collection('users').doc(userId).set({
      'fcmToken': token,
    }, SetOptions(merge: true));
  }

  // ─── REST methods ─────────────────────────────────────────────────

  Future<PageResponse<NotificationModel>> getNotificationsRest(
    String userId, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.notificationsMine(),
      queryParameters: {'page': page, 'size': size},
    );
    return PageResponse.fromJson(
      response.data['data'],
      (e) => _fromJson(e as Map<String, dynamic>),
    );
  }

  Future<void> markAsReadRest(String notificationId) async {
    await ApiClient.instance.patch(
      ApiEndpoints.notificationMarkRead(notificationId),
    );
  }

  Future<int> getUnreadCountRest(String userId) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.notificationsUnreadCount(),
    );
    final count = response.data['data']?['count'];
    return (count as num?)?.toInt() ?? 0;
  }

  Future<void> markAllAsReadRest(String userId) async {
    await ApiClient.instance.patch(ApiEndpoints.notificationsMarkAllRead());
  }

  Future<void> deleteNotificationRest(
    String userId,
    String notificationId,
  ) async {
    await ApiClient.instance.delete(
      ApiEndpoints.notificationById(notificationId),
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────────

  NotificationModel _fromJson(Map<String, dynamic> data) {
    return NotificationModel.full(
      id: data['id']?.toString() ?? '',
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      type: data['type'] ?? 'system',
      referenceId: data['referenceId'] ?? '',
      isRead: data['isRead'] ?? false,
      createdAt: _parseDate(data['createdAt']),
    );
  }

  String _parseDate(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is DateTime) return value.toIso8601String();
    return '';
  }
}
