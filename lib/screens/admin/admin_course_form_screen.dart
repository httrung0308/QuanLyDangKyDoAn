import 'package:flutter/material.dart';
import '../../models/course_model.dart';
import '../../models/user_model.dart';
import '../../services/course_service.dart';
import '../../services/user_service.dart';
import '../../utils/app_constants.dart';

// AdminCourseFormScreen: màn hình tạo mới / chỉnh sửa môn học dành cho Admin
// Truyền [course] để vào chế độ chỉnh sửa; không truyền để tạo mới
// StatefulWidget vì có nhiều state: dropdown, checkbox, Set giảng viên, controllers
class AdminCourseFormScreen extends StatefulWidget {
  // course: nullable — null = tạo mới, có giá trị = chỉnh sửa
  final CourseModel? course;

  const AdminCourseFormScreen({super.key, this.course});

  @override
  State<AdminCourseFormScreen> createState() => _AdminCourseFormScreenState();
}

class _AdminCourseFormScreenState extends State<AdminCourseFormScreen> {
  // GlobalKey<FormState>: chìa khóa để điều khiển Form và gọi validate()
  final _formKey = GlobalKey<FormState>();
  // Mỗi TextEditingController quản lý nội dung một TextField
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _yearController = TextEditingController();
  final _minSizeController = TextEditingController();
  final _maxSizeController = TextEditingController();

  // _semester: giá trị dropdown học kỳ đang chọn
  String _semester = 'HK1';
  String? _selectedFaculty;
  // _allowCustomTopic: checkbox cho phép đề tài tự chọn
  bool _allowCustomTopic = true;
  // Set<String>: tập hợp không trùng lặp chứa ID các giảng viên được chọn
  final Set<String> _lecturerIds = {};
  List<UserModel> _lecturers = [];
  bool _loadingLecturers = true;
  bool _saving = false;
  String? _lecturerLoadError;

  // getter _isEdit: true nếu đang ở chế độ chỉnh sửa (có course truyền vào)
  bool get _isEdit => widget.course != null;

  // @override initState: điền sẵn dữ liệu vào form nếu đang ở chế độ chỉnh sửa
  @override
  void initState() {
    super.initState();
    final c = widget.course;
    if (c != null) {
      // Chế độ chỉnh sửa: điền dữ liệu hiện tại vào các controller
      _codeController.text = c.code;
      _nameController.text = c.name;
      _yearController.text = c.academicYear;
      _selectedFaculty = c.faculty.isNotEmpty ? c.faculty : null;
      // .toString(): chuyển int thành String để hiển thị trong TextField
      _minSizeController.text = c.minGroupSize.toString();
      _maxSizeController.text = c.maxGroupSize.toString();
      _semester = c.semester;
      _allowCustomTopic = c.allowCustomTopic;
      // addAll: thêm tất cả ID giảng viên vào Set
      _lecturerIds.addAll(c.lecturerIds.take(1));
    } else {
      // Chế độ tạo mới: điền giá trị mặc định
      _yearController.text = '2026-2027';
      _minSizeController.text = '3';
      _maxSizeController.text = '5';
    }
    _loadLecturers();
  }

  // @override dispose: giải phóng tất cả controller khi widget bị hủy
  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _yearController.dispose();
    _minSizeController.dispose();
    _maxSizeController.dispose();
    super.dispose();
  }

  Future<void> _loadLecturers() async {
    setState(() {
      _loadingLecturers = true;
      _lecturerLoadError = null;
    });
    try {
      final page = await UserService.instance.listByRole(
        role: 'LECTURER',
        size: 100,
      );
      if (!mounted) return;
      setState(() {
        _lecturers = page.content;
        _loadingLecturers = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _lecturerLoadError = UserService.errorMessage(e);
        _loadingLecturers = false;
      });
    }
  }

  // _save: validate form, gọi REST backend và đóng màn hình khi thành công
  Future<void> _save() async {
    // validate(): kiểm tra tất cả validator, trả về false nếu có lỗi
    if (!_formKey.currentState!.validate()) return;
    if (_saving) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final c = widget.course;
    final minGroupSize = int.parse(_minSizeController.text.trim());
    final maxGroupSize = int.parse(_maxSizeController.text.trim());
    final course = CourseModel.full(
      id: c?.id ?? '',
      name: _nameController.text.trim(),
      code: c?.code ?? _codeController.text.trim(),
      semester: _semester,
      academicYear: _yearController.text.trim(),
      lecturerIds: _lecturerIds.toList(),
      faculty: _selectedFaculty ?? '',
      minGroupSize: minGroupSize,
      maxGroupSize: maxGroupSize,
      description: c?.description ?? '',
      status: c?.status ?? 'open',
      allowCustomTopic: _allowCustomTopic,
      createdAt: c?.createdAt ?? '',
      enrolledMssv: c?.enrolledMssv ?? const [],
    );

    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await CourseService.instance.updateCourse(course);
      } else {
        await CourseService.instance.createCourse(course);
      }
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          // Nội dung thông báo khác nhau tùy chế độ tạo mới hay chỉnh sửa
          content: Text(_isEdit ? 'Đã cập nhật môn học' : 'Đã tạo môn học mới'),
        ),
      );
      // Navigator.pop: đóng màn hình và quay lại danh sách
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final semesterOptions = <String>{
      _semester,
      'HK1',
      'HK2',
      'HK3',
    }.where((value) => value.isNotEmpty).toList();
    final academicYearOptions = <String>{
      _yearController.text.isEmpty ? '2026-2027' : _yearController.text,
      '2026-2027',
    }.where((value) => value.isNotEmpty).toList();

    return Scaffold(
      // Tiêu đề AppBar thay đổi theo chế độ
      appBar: AppBar(
        title: Text(_isEdit ? 'Chỉnh sửa môn học' : 'Tạo môn học'),
      ),
      // SingleChildScrollView: cuộn được khi bàn phím hiện lên
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Field mã môn học (bắt buộc)
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(labelText: 'Mã môn học *'),
                // validator: trả về chuỗi lỗi nếu rỗng, null nếu hợp lệ
                validator: (v) => (v == null || v.isEmpty) ? 'Bắt buộc' : null,
                enabled: !_isEdit,
                // TextInputAction.next: nút "Next" trên bàn phím chuyển field
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              // Field tên môn học (bắt buộc)
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên môn học *'),
                validator: (v) => (v == null || v.isEmpty) ? 'Bắt buộc' : null,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              // DropdownButtonFormField: dropdown trong Form có validator
              DropdownButtonFormField<String>(
                initialValue: _semester,
                decoration: const InputDecoration(labelText: 'Học kỳ'),
                // items: danh sách DropdownMenuItem cho từng lựa chọn
                items: semesterOptions
                    .map(
                      (semester) => DropdownMenuItem(
                        value: semester,
                        child: Text(semester),
                      ),
                    )
                    .toList(),
                // onChanged: cập nhật _semester khi người dùng chọn
                // v ?? 'HK1': nếu v null thì dùng 'HK1' (null-coalescing)
                onChanged: (v) => setState(() => _semester = v ?? 'HK1'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _yearController.text.isEmpty
                    ? '2026-2027'
                    : _yearController.text,
                decoration: const InputDecoration(labelText: 'Năm học'),
                items: academicYearOptions
                    .map(
                      (year) =>
                          DropdownMenuItem(value: year, child: Text(year)),
                    )
                    .toList(),
                onChanged: (v) => _yearController.text = v ?? '2026-2027',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedFaculty,
                decoration: const InputDecoration(labelText: 'Khoa *'),
                items: AppConstants.facultyOptions
                    .map(
                      (faculty) => DropdownMenuItem(
                        value: faculty,
                        child: Text(faculty, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() {
                  _selectedFaculty = value;
                  _lecturerIds.clear();
                }),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Bắt buộc' : null,
              ),
              const SizedBox(height: 12),
              // Hàng 2 field nhập số sinh viên min/max cạnh nhau
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _minSizeController,
                      decoration: const InputDecoration(
                        labelText: 'SV tối thiểu',
                      ),
                      // keyboardType.number: bàn phím số
                      keyboardType: TextInputType.number,
                      validator: _positiveIntValidator,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _maxSizeController,
                      decoration: const InputDecoration(labelText: 'SV tối đa'),
                      keyboardType: TextInputType.number,
                      validator: _maxGroupSizeValidator,
                      // TextInputAction.done: field cuối — nút Done trên bàn phím
                      textInputAction: TextInputAction.done,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Giảng viên phụ trách',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              _buildLecturerSelector(),
              const SizedBox(height: 8),
              // CheckboxListTile: ListTile kết hợp Checkbox
              CheckboxListTile(
                value: _allowCustomTopic,
                onChanged: (v) =>
                    setState(() => _allowCustomTopic = v ?? false),
                title: const Text('Cho phép đề tài tự chọn'),
                contentPadding: EdgeInsets.zero, // bỏ padding mặc định
                // controlAffinity.leading: đặt checkbox ở bên trái
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 24),
              // Nút lưu chính
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Lưu'),
              ),
              const SizedBox(height: 8),
              // Nút hủy quay lại màn hình trước
              TextButton(
                onPressed: _saving ? null : () => Navigator.pop(context),
                child: const Text('Hủy'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLecturerSelector() {
    final selectedFaculty = _selectedFaculty;
    if (selectedFaculty == null || selectedFaculty.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('Chọn khoa trước để hiển thị giảng viên phù hợp.'),
      );
    }

    if (_loadingLecturers) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_lecturerLoadError != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _lecturerLoadError!,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              TextButton(
                onPressed: _loadLecturers,
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    final lecturers = _lecturers
        .where((u) => u.faculty == selectedFaculty)
        .toList();

    if (lecturers.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('Chưa có giảng viên thuộc khoa đã chọn'),
      );
    }

    // Wrap: các FilterChip tự xuống dòng khi hết chỗ
    return Wrap(
      spacing: 8, // khoảng cách ngang giữa các chip
      runSpacing: 4, // khoảng cách dọc giữa các hàng chip
      children: lecturers.map((u) {
        // selected: true nếu ID giảng viên này đã được chọn
        final selected = _lecturerIds.contains(u.id);
        return FilterChip(
          label: Text(u.displayName.isNotEmpty ? u.displayName : u.email),
          selected: selected,
          onSelected: (v) => setState(() {
            if (v) {
              _lecturerIds
                ..clear()
                ..add(u.id);
            } else {
              _lecturerIds.remove(u.id);
            }
          }),
        );
      }).toList(),
    );
  }

  String? _positiveIntValidator(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null) return 'Nhập số hợp lệ';
    if (number < 1) return 'Phải lớn hơn 0';
    return null;
  }

  String? _maxGroupSizeValidator(String? value) {
    final maxError = _positiveIntValidator(value);
    if (maxError != null) return maxError;
    final min = int.tryParse(_minSizeController.text.trim()) ?? 0;
    final max = int.parse(value!.trim());
    if (max < min) return 'Phải >= tối thiểu';
    return null;
  }
}
