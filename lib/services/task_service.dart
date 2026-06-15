import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/api/paging.dart';
import '../models/task_model.dart';

String? normalizeTaskDueDateForRest(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value.toUtc().toIso8601String();
  if (value is String) {
    if (value.isEmpty) return null;
    return DateTime.tryParse(value)?.toUtc().toIso8601String();
  }
  return null;
}

class TaskService {
  TaskService._();
  static final TaskService instance = TaskService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Runtime methods (REST default; Firestore legacy below for optional paths) ─

  Stream<List<TaskModel>> getTasksStream(String groupId) {
    return Stream.fromFuture(getTasksForGroup(groupId));
  }

  Future<String> createTask(String groupId, TaskModel task) =>
      createTaskRest(groupId, task);

  Future<void> updateTask(
    String groupId,
    String taskId,
    Map<String, dynamic> updates,
  ) => updateTaskRest(taskId, _normalizeUpdatePayload(updates));

  Future<void> deleteTask(String groupId, String taskId) =>
      deleteTaskRest(taskId);

  Future<void> updateTaskStatus(String groupId, String taskId, String status) =>
      updateTaskStatusRest(taskId, status);

  Future<void> assignTask(
    String groupId,
    String taskId,
    List<String> assigneeIds,
  ) => assignTaskRest(taskId, assigneeIds);

  Future<List<TaskModel>> getTasksForGroup(String groupId) async {
    final page = await getTasksForGroupRest(groupId, size: 100);
    return page.content;
  }

  Future<TaskModel?> getTask(String groupId, String taskId) async {
    final tasks = await getTasksForGroup(groupId);
    try {
      return tasks.firstWhere((task) => task.id == taskId);
    } catch (_) {
      return null;
    }
  }

  // ─── Firestore legacy methods (quarantine; not demo runtime) ───────

  Stream<List<TaskModel>> getTasksStreamFromFirestore(String groupId) {
    return _db
        .collection('groups')
        .doc(groupId)
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => TaskModel.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<String> createTaskInFirestore(String groupId, TaskModel task) async {
    final data = task.toFirestore();
    data['createdAt'] = FieldValue.serverTimestamp();
    final ref = await _db
        .collection('groups')
        .doc(groupId)
        .collection('tasks')
        .add(data);
    return ref.id;
  }

  Future<void> updateTaskInFirestore(
    String groupId,
    String taskId,
    Map<String, dynamic> updates,
  ) async {
    final copy = Map<String, dynamic>.from(updates);
    if (copy.containsKey('dueDate')) {
      final dueDateStr = copy['dueDate'] as String?;
      copy['deadline'] = dueDateStr != null && dueDateStr.isNotEmpty
          ? DateTime.tryParse(dueDateStr)
          : null;
      copy.remove('dueDate');
    }
    if (copy.containsKey('deadline') && copy['deadline'] is String) {
      final str = copy['deadline'] as String;
      copy['deadline'] = str.isNotEmpty ? DateTime.tryParse(str) : null;
    }
    await _db
        .collection('groups')
        .doc(groupId)
        .collection('tasks')
        .doc(taskId)
        .update(copy);
  }

  Future<void> deleteTaskInFirestore(String groupId, String taskId) async {
    await _db
        .collection('groups')
        .doc(groupId)
        .collection('tasks')
        .doc(taskId)
        .delete();
  }

  Future<void> updateTaskStatusInFirestore(
    String groupId,
    String taskId,
    String status,
  ) async {
    await _db
        .collection('groups')
        .doc(groupId)
        .collection('tasks')
        .doc(taskId)
        .update({'status': status});
  }

  Future<void> assignTaskInFirestore(
    String groupId,
    String taskId,
    List<String> assigneeIds,
  ) async {
    await _db
        .collection('groups')
        .doc(groupId)
        .collection('tasks')
        .doc(taskId)
        .update({'assigneeIds': assigneeIds});
  }

  Future<List<TaskModel>> getTasksForGroupFromFirestore(String groupId) async {
    final snap = await _db
        .collection('groups')
        .doc(groupId)
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs
        .map((doc) => TaskModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<TaskModel?> getTaskFromFirestore(String groupId, String taskId) async {
    final doc = await _db
        .collection('groups')
        .doc(groupId)
        .collection('tasks')
        .doc(taskId)
        .get();
    if (!doc.exists || doc.data() == null) return null;
    return TaskModel.fromFirestore(doc.data()!, doc.id);
  }

  // ─── REST methods ─────────────────────────────────────────────────

  Future<PageResponse<TaskModel>> getTasksForGroupRest(
    String groupId, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.tasksByGroup(groupId),
    );
    return PageResponse.fromJson(
      response.data['data'],
      (e) => _fromJson(e as Map<String, dynamic>),
    );
  }

  Future<String> createTaskRest(String groupId, TaskModel task) async {
    final response = await ApiClient.instance.post(
      '${ApiEndpoints.groupById(groupId)}/tasks',
      data: _toJson(task),
    );
    return (response.data['data'])['id'].toString();
  }

  Future<void> updateTaskRest(
    String taskId,
    Map<String, dynamic> updates,
  ) async {
    await ApiClient.instance.patch(
      ApiEndpoints.taskById(taskId),
      data: updates,
    );
  }

  Future<void> deleteTaskRest(String taskId) async {
    await ApiClient.instance.delete(ApiEndpoints.taskById(taskId));
  }

  Future<void> updateTaskStatusRest(String taskId, String status) async {
    await ApiClient.instance.patch(
      '${ApiEndpoints.taskById(taskId)}/status',
      data: {'status': status},
    );
  }

  Future<void> assignTaskRest(String taskId, List<String> assigneeIds) async {
    await ApiClient.instance.patch(
      ApiEndpoints.taskById(taskId),
      data: {'assigneeIds': assigneeIds},
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────────

  TaskModel _fromJson(Map<String, dynamic> data) {
    String dueDateStr = '';
    final dueDateVal = data['deadline'] ?? data['dueDate'];
    if (dueDateVal is String) {
      dueDateStr = dueDateVal;
    } else if (dueDateVal is DateTime) {
      dueDateStr = dueDateVal.toIso8601String();
    }

    DateTime? createdAtVal;
    if (data['createdAt'] is String) {
      createdAtVal = DateTime.tryParse(data['createdAt'] as String);
    } else if (data['createdAt'] is DateTime) {
      createdAtVal = data['createdAt'] as DateTime;
    }

    return TaskModel.full(
      id: data['id']?.toString() ?? '',
      groupId: data['groupId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      assigneeIds: List<String>.from(data['assigneeIds'] ?? []),
      priority: data['priority'] ?? 'medium',
      status: data['status'] ?? 'todo',
      dueDate: dueDateStr,
      createdBy: data['createdBy']?.toString(),
      createdAt: createdAtVal,
    );
  }

  Map<String, dynamic> _toJson(TaskModel task) {
    final data = <String, dynamic>{
      'title': task.title,
      'description': task.description,
      'assigneeIds': task.assigneeIds,
      'priority': task.priority,
    };
    if (task.dueDate.isNotEmpty) {
      data['dueDate'] = normalizeTaskDueDateForRest(task.dueDate);
    }
    return data;
  }

  Map<String, dynamic> _normalizeUpdatePayload(Map<String, dynamic> updates) {
    final copy = Map<String, dynamic>.from(updates);
    if (copy.containsKey('deadline')) {
      copy['dueDate'] = _toIsoDate(copy.remove('deadline'));
    }
    if (copy.containsKey('dueDate')) {
      copy['dueDate'] = _toIsoDate(copy['dueDate']);
    }
    copy.remove('groupId');
    copy.remove('status');
    copy.remove('createdBy');
    return copy;
  }

  String? _toIsoDate(Object? value) {
    return normalizeTaskDueDateForRest(value);
  }
}
