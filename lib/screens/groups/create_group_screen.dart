import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course_model.dart';
import '../../models/group_model.dart';
import '../../providers/course_provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_constants.dart';

// CreateGroupScreen: màn hình tạo nhóm mới, ghi lên Firestore
class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  CourseModel? _selectedCourse;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // _submit: kiểm tra giới hạn 1 nhóm/môn rồi tạo nhóm mới trên Firestore
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCourse == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn môn học')),
      );
      return;
    }

    // Kiểm tra: mỗi sinh viên chỉ được 1 nhóm mỗi môn học
    final existingGroups = context.read<GroupProvider>().myGroups;
    final alreadyHasGroup = existingGroups.any(
      (g) => g.courseId == _selectedCourse!.id,
    );
    if (alreadyHasGroup) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Bạn đã có nhóm trong môn "${_selectedCourse!.name}". Mỗi môn chỉ được 1 nhóm.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final currentUser = context.read<UserProvider>().currentUser;
    if (currentUser == null) return;

    setState(() => _isSubmitting = true);
    try {
      final group = GroupModel.full(
        id: '',
        name: _nameController.text.trim(),
        courseId: _selectedCourse!.id,
        leaderId: currentUser.id,
        memberIds: [currentUser.id],
        status: 'forming',
      );
      final groupId = await context.read<GroupProvider>().createGroup(group);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tạo nhóm thành công!')),
      );
      Navigator.pop(context);
      // Tải lại nhóm vừa tạo từ Firestore để có inviteCode thật
      final createdGroup = context
          .read<GroupProvider>()
          .myGroups
          .where((g) => g.id == groupId)
          .firstOrNull;
      Navigator.pushNamed(
        context,
        AppConstants.routeGroupDetail,
        arguments: createdGroup,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final courses = context.watch<CourseProvider>().courses;

    return Scaffold(
      appBar: AppBar(title: const Text('Tạo nhóm mới')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingStandard),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              // Ô nhập tên nhóm
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Tên nhóm',
                  hintText: 'Nhập tên nhóm...',
                  prefixIcon: Icon(Icons.group_outlined),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Vui lòng nhập tên nhóm'
                    : null,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 20),
              // Chọn môn học — bottom sheet giống màn đăng ký bước 3
              _buildCourseField(context, courses),
              const SizedBox(height: 12),
              // Thông tin gợi ý
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Mỗi môn học chỉ được tạo 1 nhóm. Mã mời sẽ được tạo tự động.',
                        style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
                label: Text(_isSubmitting ? 'Đang tạo...' : 'Tạo nhóm'),
              ),
              const SizedBox(height: 12),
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

  // _buildCourseField: field chọn môn học — tap để mở bottom sheet giống màn đăng ký bước 3
  Widget _buildCourseField(BuildContext context, List<CourseModel> courses) {
    return FormField<CourseModel>(
      initialValue: _selectedCourse,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (v) => v == null ? 'Vui lòng chọn môn học' : null,
      builder: (state) {
        return InkWell(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
          onTap: courses.isEmpty
              ? null
              : () => _showCoursePicker(state, courses),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Môn học',
              prefixIcon: const Icon(Icons.school_outlined),
              suffixIcon: const Icon(Icons.arrow_drop_down),
              errorText: state.errorText,
            ),
            child: Text(
              state.value != null
                  ? '${state.value!.code} — ${state.value!.name}'
                  : (courses.isEmpty ? 'Không có môn học' : 'Chọn môn học của bạn'),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: state.value == null ? Colors.grey[600] : null,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
    );
  }

  // _showCoursePicker: mở bottom sheet chọn môn học
  Future<void> _showCoursePicker(
      FormFieldState<CourseModel> state, List<CourseModel> courses) async {
    final selected = await showModalBottomSheet<CourseModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) =>
          _CoursePickerSheet(courses: courses, currentSelection: state.value),
    );
    if (selected != null && mounted) {
      state.didChange(selected);
      setState(() => _selectedCourse = selected);
    }
  }
}

// _CoursePickerSheet: bottom sheet danh sách môn học — tách riêng để giữ CreateGroupScreen gọn
class _CoursePickerSheet extends StatelessWidget {
  final List<CourseModel> courses;
  final CourseModel? currentSelection;

  const _CoursePickerSheet({required this.courses, this.currentSelection});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Text(
            'Chọn môn học',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: courses.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 56),
              itemBuilder: (ctx, index) {
                final course = courses[index];
                final isSelected = course.id == currentSelection?.id;
                final primaryColor = Theme.of(ctx).colorScheme.primary;
                return ListTile(
                  dense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  leading: CircleAvatar(
                    radius: 14,
                    backgroundColor: isSelected
                        ? primaryColor.withValues(alpha: 0.12)
                        : Colors.grey[100],
                    child: Icon(
                      Icons.school_outlined,
                      size: 14,
                      color: isSelected ? primaryColor : Colors.grey[500],
                    ),
                  ),
                  title: Text(
                    course.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? primaryColor : Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    course.code,
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check_circle, color: primaryColor, size: 18)
                      : null,
                  onTap: () => Navigator.of(ctx).pop(course),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
