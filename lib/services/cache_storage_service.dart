/* CacheStorageService: high-level caching layer on top of SqliteService.
   Handles serialization/deserialization of models to/from JSON strings.
   Provides type-safe cache operations for courses, topics, groups, notifications, user. */
import 'dart:convert';
import '../models/course_model.dart';
import '../models/topic_model.dart';
import '../models/group_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';
import 'sqlite_service.dart';

class CacheStorageService {
  CacheStorageService._();
  static final CacheStorageService instance = CacheStorageService._();

  final SqliteService _sqlite = SqliteService.instance;

  // ── Courses ────────────────────────────────────────────────────────────────

  Future<void> cacheCourses(List<CourseModel> courses) async {
    await _sqlite.clearTable('cached_courses');
    for (final course in courses) {
      final json = jsonEncode(course.toFirestore());
      await _sqlite.upsert('cached_courses', course.id, {'data': json});
    }
  }

  Future<List<CourseModel>> getCachedCourses() async {
    final results = await _sqlite.queryAll(
      'cached_courses',
      (map) => CourseModel.fromFirestore(
        jsonDecode(map['data'] as String) as Map<String, dynamic>,
        map['id'] as String,
      ),
    );
    return results;
  }

  // ── Topics ────────────────────────────────────────────────────────────────

  Future<void> cacheTopics(List<TopicModel> topics) async {
    await _sqlite.clearTable('cached_topics');
    for (final topic in topics) {
      final json = jsonEncode(topic.toFirestore());
      await _sqlite.upsert('cached_topics', topic.id, {'data': json});
    }
  }

  Future<List<TopicModel>> getCachedTopics() async {
    final results = await _sqlite.queryAll(
      'cached_topics',
      (map) => TopicModel.fromFirestore(
        jsonDecode(map['data'] as String) as Map<String, dynamic>,
        map['id'] as String,
      ),
    );
    return results;
  }

  // ── Groups ────────────────────────────────────────────────────────────────

  Future<void> cacheGroups(List<GroupModel> groups) async {
    await _sqlite.clearTable('cached_groups');
    for (final group in groups) {
      final json = jsonEncode(group.toFirestore());
      await _sqlite.upsert('cached_groups', group.id, {'data': json});
    }
  }

  Future<List<GroupModel>> getCachedGroups() async {
    final results = await _sqlite.queryAll(
      'cached_groups',
      (map) => GroupModel.fromFirestore(
        jsonDecode(map['data'] as String) as Map<String, dynamic>,
        map['id'] as String,
      ),
    );
    return results;
  }

  // ── Notifications ─────────────────────────────────────────────────────────

  Future<void> cacheNotifications(List<NotificationModel> notifications) async {
    await _sqlite.clearTable('cached_notifications');
    for (final n in notifications) {
      final json = jsonEncode(<String, dynamic>{
        'userId': n.userId,
        'title': n.title,
        'body': n.body,
        'type': n.type,
        'referenceId': n.referenceId,
        'isRead': n.isRead,
        'createdAt': n.createdAt,
      });
      await _sqlite.upsert('cached_notifications', n.id, {'data': json});
    }
  }

  Future<List<NotificationModel>> getCachedNotifications() async {
    final results = await _sqlite.queryAll('cached_notifications', (map) {
      final data = jsonDecode(map['data'] as String) as Map<String, dynamic>;
      return NotificationModel.fromFirestore(data, map['id'] as String);
    });
    return results;
  }

  // ── Current User ─────────────────────────────────────────────────────────

  Future<void> cacheUser(UserModel user) async {
    final json = jsonEncode(user.toFirestore());
    await _sqlite.upsert('current_user', user.id, {'data': json});
  }

  Future<UserModel?> getCachedUser() async {
    final results = await _sqlite.queryAll('current_user', (map) {
      final data = jsonDecode(map['data'] as String) as Map<String, dynamic>;
      return UserModel.fromFirestore(data, map['id'] as String);
    });
    return results.isNotEmpty ? results.first : null;
  }

  // ── Invalidation ────────────────────────────────────────────────────────

  Future<void> invalidateCourse(String courseId) async {
    await _sqlite.delete('cached_courses', courseId);
  }

  Future<void> invalidateAll() async {
    await _sqlite.clearTable('cached_courses');
    await _sqlite.clearTable('cached_topics');
    await _sqlite.clearTable('cached_groups');
    await _sqlite.clearTable('cached_notifications');
  }
}
