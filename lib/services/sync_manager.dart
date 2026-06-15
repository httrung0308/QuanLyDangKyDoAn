/* SyncManager: coordinates data synchronization between REST services and local SQLite cache.
   Implements singleton pattern with network state detection via connectivity_plus.
   Triggers sync on network restore and pull-to-refresh. */
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'cache_storage_service.dart';
import 'course_service.dart';
import 'group_service.dart';
import 'notification_service.dart';

class SyncManager {
  SyncManager._();
  static final SyncManager instance = SyncManager._();

  bool _isSyncing = false;
  DateTime? _lastSyncTime;

  final CacheStorageService _cache = CacheStorageService.instance;
  final Connectivity _connectivity = Connectivity();
  StreamSubscription? _connectivitySubscription;

  Future<void> init() async {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
      results,
    ) {
      if (results.isNotEmpty &&
          results.any((r) => r != ConnectivityResult.none)) {
        syncAll();
      }
    });
    await syncAll();
  }

  void dispose() {
    _connectivitySubscription?.cancel();
  }

  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncTime => _lastSyncTime;

  Future<void> syncCourses({String? mssv}) async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final courses = await CourseService.instance.getCourses(mssv: mssv);
      await _cache.cacheCourses(courses);
      _lastSyncTime = DateTime.now();
    } catch (e) {
      debugPrint('[SyncManager] syncCourses error: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> syncTopics(String courseId) async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final topics = await CourseService.instance.getTopics(courseId);
      await _cache.cacheTopics(topics);
      _lastSyncTime = DateTime.now();
    } catch (e) {
      debugPrint('[SyncManager] syncTopics error: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> syncGroups(String userId) async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final groups = await GroupService.instance.getGroupsForUser(userId);
      await _cache.cacheGroups(groups);
      _lastSyncTime = DateTime.now();
    } catch (e) {
      debugPrint('[SyncManager] syncGroups error: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> syncNotifications(String userId) async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final page = await NotificationService.instance.getNotifications(
        userId,
        size: 100,
      );
      final notifications = page.content;
      await _cache.cacheNotifications(notifications);
      _lastSyncTime = DateTime.now();
    } catch (e) {
      debugPrint('[SyncManager] syncNotifications error: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> syncAll() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      // Load cached data first for fast UI display
      await Future.wait([_loadCachedCourses(), _loadCachedGroups()]);
      _lastSyncTime = DateTime.now();
    } catch (e) {
      debugPrint('[SyncManager] syncAll error: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _loadCachedCourses() async {
    try {
      final cached = await _cache.getCachedCourses();
      if (cached.isNotEmpty) {
        debugPrint('[SyncManager] Loaded ${cached.length} courses from cache');
      }
    } catch (e) {
      debugPrint('[SyncManager] _loadCachedCourses error: $e');
    }
  }

  Future<void> _loadCachedGroups() async {
    try {
      final cached = await _cache.getCachedGroups();
      if (cached.isNotEmpty) {
        debugPrint('[SyncManager] Loaded ${cached.length} groups from cache');
      }
    } catch (e) {
      debugPrint('[SyncManager] _loadCachedGroups error: $e');
    }
  }
}
