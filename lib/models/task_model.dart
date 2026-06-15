import 'package:cloud_firestore/cloud_firestore.dart';

/* TaskModel: class đại diện cho một nhiệm vụ (task) trong nhóm.
   Mỗi task được giao cho một hoặc nhiều thành viên, có mức ưu tiên
   (priority) và trạng thái tiến độ (status). Dùng để quản lý công việc nhóm. */
class TaskModel {
  // Private fields
  String _id;
  String _groupId;      // Nhóm sở hữu task này
  String _title;       // Tiêu đề nhiệm vụ
  String _description;  // Mô tả chi tiết công việc cần làm
  List<String> _assigneeIds;
  String _priority;    // 'low' | 'medium' | 'high'
  String _status;      // 'todo' | 'in_progress' | 'done'
  String _dueDate;     // Hạn hoàn thành (chuỗi ngày)
  String? _createdBy;  // UserId người tạo
  DateTime? _createdAt;

  // Default constructor
  TaskModel()
    : _id = '',
      _groupId = '',
      _title = '',
      _description = '',
      _assigneeIds = [],
      _priority = 'medium',
      _status = 'todo',
      _dueDate = '',
      _createdBy = null,
      _createdAt = null;

  TaskModel.full({
    required String id,
    required String groupId,
    required String title,
    String description = '',
    List<String> assigneeIds = const [],
    String priority = 'medium',
    String status = 'todo',
    String dueDate = '',
    String? createdBy,
    DateTime? createdAt,
  }) : _id = id,
       _groupId = groupId,
       _title = title,
       _description = description,
       _assigneeIds = List<String>.from(assigneeIds),
       _priority = priority,
       _status = status,
       _dueDate = dueDate,
       _createdBy = createdBy,
       _createdAt = createdAt;

  // Getters
  String get id => _id;
  String get groupId => _groupId;
  String get title => _title;
  String get description => _description;
  List<String> get assigneeIds => List.unmodifiable(_assigneeIds);
  String get priority => _priority;
  String get status => _status;
  String get dueDate => _dueDate;
  String? get createdBy => _createdBy;
  DateTime? get createdAt => _createdAt;

  // Computed getters
  bool get isTodo => _status == 'todo';
  bool get isInProgress => _status == 'in_progress';
  bool get isDone => _status == 'done';
  bool get isHighPriority => _priority == 'high';

  // Setters
  set title(String value) { if (value.isNotEmpty) _title = value; }
  set description(String value) => _description = value;
  set dueDate(String value) => _dueDate = value;

  set priority(String value) {
    if (['low', 'medium', 'high'].contains(value)) _priority = value;
  }

  set status(String value) {
    if (['todo', 'in_progress', 'done'].contains(value)) _status = value;
  }

  void addAssignee(String userId) {
    if (!_assigneeIds.contains(userId)) _assigneeIds.add(userId);
  }

  void removeAssignee(String userId) => _assigneeIds.remove(userId);

  // fromFirestore: tạo TaskModel từ Firestore document
  static TaskModel fromFirestore(Map<String, dynamic> data, String id) {
    String dueDateStr = '';
    final dueDateVal = data['deadline'];
    if (dueDateVal is Timestamp) {
      dueDateStr = dueDateVal.toDate().toIso8601String();
    } else if (dueDateVal is DateTime) {
      dueDateStr = dueDateVal.toIso8601String();
    } else if (dueDateVal is String) {
      dueDateStr = dueDateVal;
    }

    DateTime? createdAtVal;
    if (data['createdAt'] is Timestamp) {
      createdAtVal = (data['createdAt'] as Timestamp).toDate();
    } else if (data['createdAt'] is DateTime) {
      createdAtVal = data['createdAt'] as DateTime;
    }

    return TaskModel.full(
      id: id,
      groupId: data['groupId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      assigneeIds: List<String>.from(data['assigneeIds'] ?? []),
      priority: data['priority'] ?? 'medium',
      status: data['status'] ?? 'todo',
      dueDate: dueDateStr,
      createdBy: data['createdBy'],
      createdAt: createdAtVal,
    );
  }

  // toFirestore: chuyển TaskModel thành Map để ghi lên Firestore
  Map<String, dynamic> toFirestore() => {
    'groupId': _groupId,
    'title': _title,
    'description': _description,
    'assigneeIds': _assigneeIds,
    'priority': _priority,
    'status': _status,
    'deadline': _dueDate.isNotEmpty ? DateTime.tryParse(_dueDate) : null,
    'createdBy': _createdBy,
  };

  // copyWith: tạo bản sao với các field được cập nhật
  TaskModel copyWith({
    String? id,
    String? groupId,
    String? title,
    String? description,
    List<String>? assigneeIds,
    String? priority,
    String? status,
    String? dueDate,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return TaskModel.full(
      id: id ?? _id,
      groupId: groupId ?? _groupId,
      title: title ?? _title,
      description: description ?? _description,
      assigneeIds: assigneeIds ?? List<String>.from(_assigneeIds),
      priority: priority ?? _priority,
      status: status ?? _status,
      dueDate: dueDate ?? _dueDate,
      createdBy: createdBy ?? _createdBy,
      createdAt: createdAt ?? _createdAt,
    );
  }

  @override
  String toString() =>
      'TaskModel(id: $_id, title: $_title, priority: $_priority, status: $_status)';
}
