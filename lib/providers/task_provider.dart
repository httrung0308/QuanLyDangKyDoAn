import 'package:flutter/widgets.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

// TaskProvider: quản lý trạng thái tasks cho một nhóm
// Tải task từ REST backend; refresh sau mỗi thao tác thay đổi dữ liệu
class TaskProvider extends ChangeNotifier {
  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String? _error;
  String _filterStatus = 'all'; // 'all' | 'todo' | 'in_progress' | 'done'
  String? _currentGroupId;
  int _loadToken = 0;

  List<TaskModel> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filterStatus => _filterStatus;

  // filteredTasks: getter trả về danh sách task theo bộ lọc hiện tại
  List<TaskModel> get filteredTasks {
    switch (_filterStatus) {
      case 'todo':
        return _tasks.where((t) => t.isTodo).toList();
      case 'in_progress':
        return _tasks.where((t) => t.isInProgress).toList();
      case 'done':
        return _tasks.where((t) => t.isDone).toList();
      default:
        return List.unmodifiable(_tasks);
    }
  }

  // tasksByDeadline: getter trả về task đã sort theo deadline (gần nhất trước)
  List<TaskModel> get tasksByDeadline {
    final sorted = List<TaskModel>.from(_tasks);
    sorted.sort((a, b) {
      if (a.dueDate.isEmpty && b.dueDate.isEmpty) return 0;
      if (a.dueDate.isEmpty) return 1;
      if (b.dueDate.isEmpty) return -1;
      return a.dueDate.compareTo(b.dueDate);
    });
    return sorted;
  }

  // loadTasks: tải danh sách task từ REST backend
  Future<void> loadTasks(String groupId) async {
    if (groupId.isEmpty) return;
    _currentGroupId = groupId;
    final token = ++_loadToken;
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());

    try {
      final tasks = await TaskService.instance.getTasksForGroup(groupId);
      if (_currentGroupId != groupId || token != _loadToken) return;
      _tasks = tasks;
      _error = null;
    } catch (e) {
      if (_currentGroupId != groupId || token != _loadToken) return;
      _error = 'Không thể tải công việc';
    }
    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // setFilter: cập nhật bộ lọc trạng thái
  void setFilter(String status) {
    _filterStatus = status;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // createTask: tạo task mới
  Future<String?> createTask(TaskModel task, {String? groupId}) async {
    final targetGroupId = groupId ?? _currentGroupId;
    if (targetGroupId == null || targetGroupId.isEmpty) return null;
    try {
      final id = await TaskService.instance.createTask(targetGroupId, task);
      await loadTasks(targetGroupId);
      return id;
    } catch (e) {
      _error = 'Không thể tạo công việc';
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return null;
    }
  }

  // updateTask: cập nhật các field của task
  Future<bool> updateTask(String taskId, Map<String, dynamic> updates) async {
    if (_currentGroupId == null) return false;
    try {
      await TaskService.instance.updateTask(_currentGroupId!, taskId, updates);
      await loadTasks(_currentGroupId!);
      return true;
    } catch (e) {
      _error = 'Không thể cập nhật công việc';
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return false;
    }
  }

  // deleteTask: xóa task
  Future<bool> deleteTask(String taskId) async {
    if (_currentGroupId == null) return false;
    try {
      await TaskService.instance.deleteTask(_currentGroupId!, taskId);
      await loadTasks(_currentGroupId!);
      return true;
    } catch (e) {
      _error = 'Không thể xóa công việc';
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return false;
    }
  }

  // updateStatus: cập nhật trạng thái task
  Future<bool> updateStatus(String taskId, String status) async {
    if (_currentGroupId == null) return false;
    try {
      await TaskService.instance.updateTaskStatus(
        _currentGroupId!,
        taskId,
        status,
      );
      await loadTasks(_currentGroupId!);
      return true;
    } catch (e) {
      _error = 'Không thể cập nhật trạng thái';
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return false;
    }
  }

  // assignMembers: cập nhật danh sách người được giao
  Future<bool> assignMembers(String taskId, List<String> assigneeIds) async {
    if (_currentGroupId == null) return false;
    try {
      await TaskService.instance.assignTask(
        _currentGroupId!,
        taskId,
        assigneeIds,
      );
      await loadTasks(_currentGroupId!);
      return true;
    } catch (e) {
      _error = 'Không thể giao công việc';
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return false;
    }
  }

  // clearError: xóa thông báo lỗi
  void clearError() {
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }
}
