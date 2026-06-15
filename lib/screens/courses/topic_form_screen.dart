import 'package:flutter/material.dart';
import '../../models/course_model.dart';
import '../../models/topic_model.dart';
import '../../providers/group_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/course_service.dart';
import 'package:provider/provider.dart';

/// Màn hình tạo/chỉnh sửa đề tài dành cho giảng viên hoặc sinh viên đề xuất.
/// Truyền [topic] để vào chế độ chỉnh sửa; truyền [courseId] để tạo mới.
class TopicFormScreen extends StatefulWidget {
  final TopicModel? topic;
  final String courseId; // courseId bắt buộc khi tạo mới
  const TopicFormScreen({super.key, this.topic, this.courseId = ''});

  @override
  State<TopicFormScreen> createState() => _TopicFormScreenState();
}

class _TopicFormScreenState extends State<TopicFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _maxGroupsCtrl = TextEditingController(text: '1');

  String _difficulty = 'medium';
  // _techs: danh sách công nghệ đã thêm
  final List<String> _techs = [];
  // _techInputCtrl: ô nhập công nghệ mới (chỉ 1 ô, nằm ở cuối danh sách)
  final _techInputCtrl = TextEditingController();
  final _techInputFocus = FocusNode();
  bool _isSaving = false;

  bool get _isEdit => widget.topic != null;
  bool get _isLecturer =>
      context.read<UserProvider>().currentUser?.isLecturer ?? false;
  bool get _isStudent => !_isLecturer && !_isEdit;
  CourseModel? _course;

  String _requiredGroupSizeLabel(CourseModel course) {
    if (course.minGroupSize == course.maxGroupSize) {
      return '${course.minGroupSize}';
    }
    return '${course.minGroupSize}-${course.maxGroupSize}';
  }

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final t = widget.topic!;
      _titleCtrl.text = t.title;
      _descCtrl.text = t.description;
      _maxGroupsCtrl.text = '${t.maxGroups}';
      _difficulty = t.difficulty;
      _techs.addAll(t.technologies);
    }
    _loadCourse();
  }

  Future<void> _loadCourse() async {
    if (widget.courseId.isNotEmpty) {
      _course = await CourseService.instance.getCourse(widget.courseId);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _maxGroupsCtrl.dispose();
    _techInputCtrl.dispose();
    _techInputFocus.dispose();
    super.dispose();
  }

  // _addTech: thêm công nghệ từ ô input
  void _addTech() {
    final tech = _techInputCtrl.text.trim();
    if (tech.isEmpty) return;
    if (_techs.contains(tech)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Công nghệ đã tồn tại'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    setState(() {
      _techs.add(tech);
      _techInputCtrl.clear();
    });
    // Giữ focus ở ô input để tiếp tục nhập
    _techInputFocus.requestFocus();
  }

  // _removeTech: xóa công nghệ tại index
  void _removeTech(int index) {
    setState(() {
      _techs.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Sửa đề tài' : 'Thêm đề tài mới')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTitleField(),
              const SizedBox(height: 16),
              _buildDescField(),
              const SizedBox(height: 16),
              _buildTechSection(),
              const SizedBox(height: 16),
              if (!_isStudent) _buildDifficultyDropdown(),
              if (!_isStudent) const SizedBox(height: 16),
              _buildMaxGroupsField(),
              const SizedBox(height: 32),
              _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleCtrl,
      decoration: const InputDecoration(labelText: 'Tên đề tài *'),
      validator: (v) =>
          (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tên đề tài' : null,
    );
  }

  Widget _buildDescField() {
    return TextFormField(
      controller: _descCtrl,
      decoration: const InputDecoration(
        labelText: 'Mô tả',
        alignLabelWithHint: true,
      ),
      maxLines: 4,
    );
  }

  Widget _buildTechSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Công nghệ sử dụng',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 8),
        // Hiển thị các tech đã thêm dưới dạng chips
        if (_techs.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: _techs.asMap().entries.map((entry) {
              return Chip(
                label: Text(
                  entry.value,
                  style: const TextStyle(color: Colors.black87),
                ),
                backgroundColor: Colors.grey[200],
                onDeleted: () => _removeTech(entry.key),
                deleteIconColor: Colors.red[400],
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
        ],
        // Ô nhập công nghệ mới + nút +
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _techInputCtrl,
                focusNode: _techInputFocus,
                decoration: InputDecoration(
                  hintText: _techs.isEmpty
                      ? 'VD: Flutter, Firebase, NodeJS...'
                      : 'Thêm công nghệ...',
                  isDense: true,
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.5),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                ),
                onSubmitted: (_) => _addTech(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _addTech,
              icon: const Icon(Icons.add_circle_outline),
              color: Theme.of(context).primaryColor,
              tooltip: 'Thêm',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDifficultyDropdown() {
    return SizedBox(
      width: double.infinity,
      child: DropdownButtonFormField<String>(
        initialValue: _difficulty,
        decoration: const InputDecoration(labelText: 'Mức độ khó'),
        items: const [
          DropdownMenuItem(value: 'easy', child: Text('Dễ')),
          DropdownMenuItem(value: 'medium', child: Text('Trung bình')),
          DropdownMenuItem(value: 'hard', child: Text('Khó')),
        ],
        onChanged: (v) => setState(() => _difficulty = v ?? 'medium'),
      ),
    );
  }

  Widget _buildMaxGroupsField() {
    // Ẩn hoàn toàn với sinh viên (không hiện cả label lẫn field)
    if (_isStudent) {
      return const SizedBox.shrink();
    }
    return TextFormField(
      controller: _maxGroupsCtrl,
      decoration: const InputDecoration(labelText: 'Số nhóm tối đa *'),
      keyboardType: TextInputType.number,
      validator: (v) {
        final n = int.tryParse(v ?? '');
        if (n == null || n < 1) return 'Vui lòng nhập số nguyên dương';
        return null;
      },
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: _isSaving ? null : () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _isSaving ? null : () => _save(context),
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isStudent ? 'Gửi' : 'Lưu'),
          ),
        ),
      ],
    );
  }

  // _save: validate form và ghi lên Firestore
  Future<void> _save(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final courseId = _isEdit ? widget.topic!.courseId : widget.courseId;
    if (courseId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lỗi: không xác định được môn học.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final currentUser = context.read<UserProvider>().currentUser;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _isSaving = true);

    // Sinh viên đề xuất: difficulty = medium, maxGroups = 1
    final difficulty = _isStudent ? 'medium' : _difficulty;
    final maxGroups = _isStudent ? 1 : int.parse(_maxGroupsCtrl.text);
    final lecturerId = _isEdit
        ? widget.topic!.lecturerId
        : (_isStudent ? '' : (currentUser?.id ?? ''));

    try {
      String proposingGroupId = '';
      if (_isStudent) {
        // Lấy nhóm của sinh viên trong môn học này
        final groups = context.read<GroupProvider>().myGroups;
        final userGroup = groups
            .where((g) => g.courseId == courseId)
            .firstOrNull;
        if (userGroup == null) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text(
                'Bạn cần có nhóm trong môn học này để đề xuất đề tài.',
              ),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => _isSaving = false);
          return;
        }
        // Validate group size against course requirements
        if (_course != null) {
          final memberCount = userGroup.memberIds.length;
          if (memberCount < _course!.minGroupSize ||
              memberCount > _course!.maxGroupSize) {
            final requiredSize = _requiredGroupSizeLabel(_course!);
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  'Nhóm cần có $requiredSize thành viên (hiện tại: $memberCount)',
                ),
                backgroundColor: Colors.red,
              ),
            );
            setState(() => _isSaving = false);
            return;
          }
        }
        proposingGroupId = userGroup.id;
      }

      if (_isEdit) {
        final updated = TopicModel.full(
          id: widget.topic!.id,
          courseId: courseId,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          technologies: List<String>.from(_techs),
          difficulty: difficulty,
          maxGroups: maxGroups,
          currentGroups: widget.topic!.currentGroups,
          lecturerId: widget.topic!.lecturerId,
          isCustom: widget.topic!.isCustom,
          status: widget.topic!.status,
          proposingGroupId: widget.topic!.proposingGroupId,
          proposingGroupName: widget.topic!.proposingGroupName,
        );
        await CourseService.instance.updateTopic(updated);
      } else {
        // Sinh viên đề xuất: proposingGroupId = nhóm của họ, currentGroups = 1
        final newTopic = TopicModel.full(
          id: '',
          courseId: courseId,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          technologies: List<String>.from(_techs),
          difficulty: difficulty,
          maxGroups: maxGroups,
          currentGroups: _isStudent ? 1 : 0,
          lecturerId: lecturerId,
          isCustom: _isStudent,
          status: _isStudent ? 'pending' : 'active',
          proposingGroupId: proposingGroupId,
        );
        await CourseService.instance.createTopic(newTopic);
      }

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Đã cập nhật đề tài!'
                : (_isStudent ? 'Đã gửi đề tài!' : 'Đã tạo đề tài!'),
          ),
          backgroundColor: Colors.green,
        ),
      );
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
