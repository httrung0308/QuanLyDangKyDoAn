import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/user_service.dart';

// TaskFormScreen: màn hình tạo/chỉnh sửa công việc (task) trong nhóm
class TaskFormScreen extends StatefulWidget {
  final GroupModel? group;
  final TaskModel? task;
  final String? groupId;

  const TaskFormScreen({super.key, this.group, this.task, this.groupId});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String _priority = 'medium';
  DateTime? _dueDate;
  final Set<String> _assigneeIds = {};
  List<UserModel> _groupMembers = [];
  bool _loadingMembers = false;

  bool get _isEdit => widget.task != null;
  String get _effectiveGroupId => widget.group?.id ?? widget.groupId ?? '';
  List<String> get _memberIds => widget.group?.memberIds ?? [];

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    if (t != null) {
      _titleController.text = t.title;
      _descController.text = t.description;
      _priority = t.priority;
      _assigneeIds.addAll(t.assigneeIds);
      if (t.dueDate.isNotEmpty) {
        _dueDate = DateTime.tryParse(t.dueDate);
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadGroupMembers());
  }

  Future<void> _loadGroupMembers() async {
    final memberIds = _memberIds;
    if (memberIds.isEmpty) return;
    setState(() => _loadingMembers = true);
    try {
      final members = await UserService.instance.getUsersByIds(memberIds);
      setState(() {
        _groupMembers = members;
        _loadingMembers = false;
      });
    } catch (e) {
      setState(() => _loadingMembers = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    // Pick date first
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate == null) return;
    if (!mounted) return;

    // Then pick time
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _dueDate != null
          ? TimeOfDay.fromDateTime(_dueDate!)
          : TimeOfDay.now(),
    );
    if (pickedTime == null) {
      // If time picker cancelled but date was picked, set to 23:59
      setState(
        () => _dueDate = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          23,
          59,
        ),
      );
      return;
    }

    setState(
      () => _dueDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_effectiveGroupId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Không xác định được nhóm')));
      return;
    }

    final userProvider = context.read<UserProvider>();
    final currentUserId = userProvider.currentUser?.id ?? '';
    final group = _effectiveGroup;

    // Chỉ trưởng nhóm mới được giao công việc
    if (group != null && group.leaderId != currentUserId && !_isEdit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chỉ trưởng nhóm mới được giao công việc'),
        ),
      );
      return;
    }

    final task = TaskModel.full(
      id: _isEdit ? widget.task!.id : '',
      groupId: _effectiveGroupId,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      assigneeIds: _assigneeIds.toList(),
      priority: _priority,
      status: _isEdit ? widget.task!.status : 'todo',
      dueDate: _dueDate != null ? _dueDate!.toIso8601String() : '',
      createdBy: _isEdit ? widget.task!.createdBy : currentUserId,
    );

    bool success;
    final taskProvider = context.read<TaskProvider>();
    if (_isEdit) {
      success = await taskProvider.updateTask(
        widget.task!.id,
        task.toFirestore(),
      );
    } else {
      final createdId = await taskProvider.createTask(
        task,
        groupId: _effectiveGroupId,
      );
      success = createdId != null;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (_isEdit ? 'Đã cập nhật công việc' : 'Đã tạo công việc mới')
              : 'Lỗi khi lưu công việc',
        ),
      ),
    );
    if (success) Navigator.pop(context);
  }

  GroupModel? get _effectiveGroup => widget.group;

  List<UserModel> get _displayMembers {
    if (_loadingMembers) return [];
    return _groupMembers;
  }

  @override
  Widget build(BuildContext context) {
    final displayMembers = _displayMembers;
    final userProvider = context.watch<UserProvider>();
    final currentUserId = userProvider.currentUser?.id ?? '';
    final isLeader = _effectiveGroup?.leaderId == currentUserId;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Chỉnh sửa công việc' : 'Tạo công việc'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề *',
                  prefixIcon: Icon(Icons.task_outlined),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Vui lòng nhập tiêu đề'
                    : null,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Mô tả',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _priority,
                decoration: const InputDecoration(
                  labelText: 'Mức độ ưu tiên',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: 'high', child: Text('Cao')),
                  DropdownMenuItem(value: 'medium', child: Text('Trung bình')),
                  DropdownMenuItem(value: 'low', child: Text('Thấp')),
                ],
                onChanged: (v) => setState(() => _priority = v ?? 'medium'),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(
                  _dueDate == null
                      ? 'Chọn hạn chót'
                      : 'Hạn: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year} ${_dueDate!.hour.toString().padLeft(2, '0')}:${_dueDate!.minute.toString().padLeft(2, '0')}',
                ),
                trailing: TextButton(
                  onPressed: _pickDateTime,
                  child: const Text('Chọn'),
                ),
              ),
              const Divider(),
              const Text(
                'Người thực hiện',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              if (!isLeader && !_isEdit)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Chỉ trưởng nhóm mới được giao công việc',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else if (_loadingMembers)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (displayMembers.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Không tìm thấy thành viên nhóm',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: displayMembers.map((user) {
                    final selected = _assigneeIds.contains(user.id);
                    return FilterChip(
                      label: Text(
                        user.displayName,
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.black,
                        ),
                      ),
                      selected: selected,
                      backgroundColor: Colors.grey[200],
                      selectedColor: Colors.blue,
                      onSelected: (val) => setState(() {
                        if (val) {
                          _assigneeIds.add(user.id);
                        } else {
                          _assigneeIds.remove(user.id);
                        }
                      }),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _save,
                child: Text(_isEdit ? 'Cập nhật' : 'Tạo công việc'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
