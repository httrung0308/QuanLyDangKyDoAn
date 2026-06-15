import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course_milestone_model.dart';
import '../../models/course_model.dart';
import '../../providers/group_provider.dart';
import '../../providers/topic_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/user_service.dart';
import '../../utils/app_constants.dart';
import '../../services/group_service.dart';
import '../../services/course_service.dart';
import '../../services/registration_service.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../widgets/common/status_badge_widget.dart';
import '../../widgets/common/topic_card_widget.dart';
import '../../widgets/common/user_avatar_widget.dart';

// CourseDetailScreen: màn hình chi tiết môn học với 3 tab: Thông tin, Đề tài, Nhóm
// StatefulWidget vì cần quản lý TabController
class CourseDetailScreen extends StatefulWidget {
  // course: nullable — nếu không truyền vào sẽ dùng mock data
  final CourseModel? course;
  const CourseDetailScreen({super.key, this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

// TickerProviderStateMixin: dùng vì số tab có thể đổi theo quyền người dùng,
// nên TabController có thể được tạo lại khi màn hình đang sống.
class _CourseDetailScreenState extends State<CourseDetailScreen>
    with TickerProviderStateMixin {
  // late: khai báo biến sẽ được khởi tạo sau (trong initState), không phải ngay lập tức
  late TabController _tabController;
  late CourseModel _course;
  // _topicsKey: tăng khi cần reload _TopicsTab (ép tạo lại ChangeNotifierProvider)
  int _topicsKey = 0;
  // _tabIndex: track tab hiện tại để điều khiển FAB visibility (dùng setState thay vì ListenableBuilder)
  int _tabIndex = 0;
  bool _canViewStudentList = false;

  // _lecturerNames: map từ lecturerId → displayName
  Map<String, String> _lecturerNames = {};
  // _groupHasTopic: kiểm tra nhóm đã có đề tài chưa (proposed hoặc registered)
  bool _groupHasTopic = false;
  bool _loadingGroupTopic = true;

  @override
  void initState() {
    super.initState();
    _course = widget.course ?? CourseModel();
    // TabController: điều khiển tab, length = số tab, vsync = this (từ mixin)
    // vsync: giúp animation chỉ chạy khi widget đang hiển thị, tiết kiệm pin
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadLecturerNames();
    _checkGroupHasTopic();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = Provider.of<UserProvider>(context).currentUser;
    final canViewStudentList =
        user?.isLecturer == true && _course.lecturerIds.contains(user!.id);
    final tabCount = canViewStudentList ? 4 : 3;
    if (_canViewStudentList != canViewStudentList ||
        _tabController.length != tabCount) {
      _canViewStudentList = canViewStudentList;
      _replaceTabController(tabCount);
    }
  }

  void _replaceTabController(int length) {
    final nextIndex = _tabController.index.clamp(0, length - 1);
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _tabController = TabController(
      length: length,
      vsync: this,
      initialIndex: nextIndex,
    );
    _tabController.addListener(_onTabChanged);
    _tabIndex = nextIndex;
  }

  Future<void> _loadLecturerNames() async {
    final ids = _course.lecturerIds;
    if (ids.isEmpty) return;
    final names = await UserService.instance.getUserNamesByIds(ids);
    if (mounted) setState(() => _lecturerNames = names);
  }

  Future<void> _checkGroupHasTopic() async {
    final user = context.read<UserProvider>().currentUser;
    if (user == null) {
      if (mounted) setState(() => _loadingGroupTopic = false);
      return;
    }
    if (user.isLecturer || user.isAdmin) {
      if (mounted) setState(() => _loadingGroupTopic = false);
      return;
    }
    final groups = context.read<GroupProvider>().myGroups;
    final myGroup = groups.where((g) => g.courseId == _course.id).firstOrNull;
    if (myGroup == null) {
      if (mounted) setState(() => _loadingGroupTopic = false);
      return;
    }
    // Kiểm tra nhóm đã propose đề tài tùy chỉnh chưa
    final topics = await CourseService.instance.getTopics(_course.id);
    final hasProposed = topics.any((t) => t.proposingGroupId == myGroup.id);
    if (hasProposed) {
      if (mounted) {
        setState(() {
          _groupHasTopic = true;
          _loadingGroupTopic = false;
        });
      }
      return;
    }
    // Kiểm tra nhóm đã đăng ký đề tài chưa
    final hasRegistered = await RegistrationService.instance
        .groupHasRegistrationInCourse(myGroup.id, _course.id);
    if (mounted) {
      setState(() {
        _groupHasTopic = hasRegistered;
        _loadingGroupTopic = false;
      });
    }
  }

  bool get _canAddTopic {
    final user = context.read<UserProvider>().currentUser;
    if (user == null) return false;
    if (!_course.isOpen) return false;
    // Giảng viên/admin luôn được thêm đề tài
    if (user.isLecturer || user.isAdmin) return true;
    // Sinh viên: phải kiểm tra allowCustomTopic của môn học
    if (!_course.allowCustomTopic) return false;
    if (_loadingGroupTopic) return false;
    return !_groupHasTopic;
  }

  String _getLecturerDisplayName(List<String> lecturerIds) {
    if (lecturerIds.isEmpty) return 'Chưa có giảng viên';
    return _lecturerNames[lecturerIds.first] ?? 'Giảng viên';
  }

  // _onTabChanged: cập nhật _tabIndex khi tab thay đổi (tránh dùng ListenableBuilder cho FAB)
  // ListenableBuilder gây rebuild liên tục trong animation frame → xung đột hero FAB khi navigate
  void _onTabChanged() {
    if (mounted && _tabController.index != _tabIndex) {
      setState(() => _tabIndex = _tabController.index);
    }
  }

  // @override dispose: giải phóng TabController khi widget bị hủy
  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.select<UserProvider, String?>(
      (provider) => provider.currentUser?.id,
    );
    final currentRole = context.select<UserProvider, String?>(
      (provider) => provider.currentUser?.role,
    );
    final canManageCourse =
        currentRole == 'admin' ||
        (currentRole == 'lecturer' &&
            currentUser != null &&
            _course.lecturerIds.contains(currentUser));
    final canEditMilestones = canManageCourse && _course.isOpen;
    final canCloseCourse = canEditMilestones && _course.isOpen;
    final tabs = [
      const Tab(text: 'Thông tin'),
      const Tab(text: 'Đề tài'),
      const Tab(text: 'Nhóm'),
      if (_canViewStudentList) const Tab(text: 'Danh sách SV'),
    ];

    return Scaffold(
      appBar: AppBar(
        // maxLines: giới hạn dòng; overflow.ellipsis: thêm "..." nếu quá dài
        title: Text(_course.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        // bottom: widget hiển thị bên dưới AppBar (thường là TabBar)
        bottom: TabBar(
          controller: _tabController,
          tabs: tabs,
          isScrollable: _canViewStudentList,
          tabAlignment: _canViewStudentList ? TabAlignment.start : null,
          padding: _canViewStudentList
              ? const EdgeInsets.only(left: 8)
              : EdgeInsets.zero,
        ),
      ),
      // FAB chỉ hiển thị ở tab Đề tài (index 1)
      // heroTag: null — tắt hero animation để tránh xung đột khi navigate
      // null thay vì SizedBox.shrink() để Scaffold xử lý đúng trạng thái "không có FAB"
      floatingActionButton: _tabIndex != 1
          ? null
          : FloatingActionButton.extended(
              heroTag: null,
              onPressed: _canAddTopic
                  ? () async {
                      final added = await Navigator.pushNamed(
                        context,
                        '/topics/form',
                        arguments: _course.id,
                      );
                      if (added == true && mounted) {
                        setState(() => _topicsKey++);
                      }
                    }
                  : null,
              backgroundColor: _canAddTopic ? null : Colors.grey[400],
              icon: const Icon(Icons.add),
              label: const Text('Thêm đề tài'),
            ),
      // TabBarView: nội dung tương ứng với từng tab
      // Phải khớp số lượng children với TabBar
      body: TabBarView(
        controller: _tabController,
        children: [
          _InfoTab(
            course: _course,
            lecturer: _getLecturerDisplayName(_course.lecturerIds),
            canEditMilestones: canEditMilestones,
            canCloseCourse: canCloseCourse,
            onCourseUpdated: (course) => setState(() => _course = course),
          ),
          _TopicsTab(
            key: ValueKey(_topicsKey),
            courseId: _course.id,
            lecturerNames: _lecturerNames,
          ),
          _GroupsTab(courseId: _course.id),
          if (_canViewStudentList) _CourseStudentsTab(courseId: _course.id),
        ],
      ),
    );
  }
}

// _InfoTab: tab thông tin chi tiết của môn học
// Widget riêng để tách logic và dễ đọc hơn
class _InfoTab extends StatelessWidget {
  final CourseModel course;
  final String lecturer;
  final bool canEditMilestones;
  final bool canCloseCourse;
  final ValueChanged<CourseModel> onCourseUpdated;

  const _InfoTab({
    required this.course,
    required this.lecturer,
    required this.canEditMilestones,
    required this.canCloseCourse,
    required this.onCourseUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.paddingStandard),
      children: [
        _buildHeaderCard(), // thẻ mã môn, trạng thái, mô tả
        const SizedBox(height: 12),
        _buildInfoCard(), // thẻ thông tin giảng viên và nhóm
        const SizedBox(height: 12),
        _buildMilestonesCard(context), // thẻ mốc thời gian
        if (canCloseCourse) ...[
          const SizedBox(height: 16),
          _buildCloseCourseButton(context),
        ],
      ],
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  course.code,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                // StatusBadgeWidget: widget tùy chỉnh hiển thị badge trạng thái
                StatusBadgeWidget(status: course.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${course.semester} - ${course.academicYear}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 10),
            Text(
              course.description.isEmpty
                  ? 'Không có mô tả.'
                  : course.description,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thông tin giảng viên',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            // Divider: đường kẻ ngang, height là chiều cao tổng (bao gồm padding)
            const Divider(height: 16),
            _infoRow(Icons.person_outline, 'Giảng viên', lecturer),
            const SizedBox(height: 8),
            _infoRow(Icons.group_outlined, 'Nhóm', _groupSizeLabel()),
            const SizedBox(height: 8),
            _infoRow(
              Icons.edit_note_outlined,
              'Đề tài tự chọn',
              course.allowCustomTopic ? 'Có' : 'Không',
            ),
          ],
        ),
      ),
    );
  }

  String _groupSizeLabel() {
    if (course.minGroupSize == course.maxGroupSize) {
      return '${course.minGroupSize} sinh viên';
    }
    return '${course.minGroupSize}-${course.maxGroupSize} sinh viên';
  }

  // _infoRow: dòng thông tin với icon, nhãn và giá trị
  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[500]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        // Expanded: giúp text value không bị tràn ra ngoài
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildMilestonesCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Mốc thời gian',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                ),
                if (canEditMilestones)
                  TextButton.icon(
                    onPressed: () => _showAddMilestoneDialog(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Thêm'),
                  ),
              ],
            ),
            const Divider(height: 16),
            if (course.milestones.isEmpty)
              Text(
                'Chưa có mốc thời gian.',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              )
            else
              ...course.milestones.map(
                (milestone) => _buildMilestoneItem(
                  'Tuần ${milestone.weekNumber}',
                  milestone.title,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddMilestoneDialog(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<CourseMilestoneModel>(
      context: context,
      builder: (_) => const _AddMilestoneDialog(),
    );
    if (result == null) return;

    final nextMilestones = [...course.milestones, result]
      ..sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
    final updated = CourseModel.full(
      id: course.id,
      name: course.name,
      code: course.code,
      semester: course.semester,
      academicYear: course.academicYear,
      faculty: course.faculty,
      lecturerIds: course.lecturerIds,
      minGroupSize: course.minGroupSize,
      maxGroupSize: course.maxGroupSize,
      description: course.description,
      status: course.status,
      allowCustomTopic: course.allowCustomTopic,
      milestones: nextMilestones,
      createdAt: course.createdAt,
      enrolledMssv: course.enrolledMssv,
    );
    try {
      await CourseService.instance.updateCourseMilestones(
        course.id,
        nextMilestones,
      );
      if (!context.mounted) return;
      onCourseUpdated(updated);
      messenger.showSnackBar(
        const SnackBar(content: Text('Đã thêm mốc thời gian')),
      );
    } catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Widget _buildCloseCourseButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: () => _confirmCloseCourse(context),
        style: FilledButton.styleFrom(
          backgroundColor: Colors.red[700],
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: const Text('Kết thúc môn học'),
      ),
    );
  }

  Future<void> _confirmCloseCourse(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kết thúc môn học?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Môn học sẽ được chuyển sang trạng thái đã đóng và không nhận thao tác đăng ký mới.',
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Hủy'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red[700],
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Kết thúc'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;

    final updated = _copyCourseWithStatus('closed');
    try {
      await CourseService.instance.updateCourseStatus(course.id, 'closed');
      if (!context.mounted) return;
      onCourseUpdated(updated);
      messenger.showSnackBar(
        const SnackBar(content: Text('Đã kết thúc môn học')),
      );
    } catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
      );
    }
  }

  CourseModel _copyCourseWithStatus(String status) {
    return CourseModel.full(
      id: course.id,
      name: course.name,
      code: course.code,
      semester: course.semester,
      academicYear: course.academicYear,
      faculty: course.faculty,
      lecturerIds: course.lecturerIds,
      minGroupSize: course.minGroupSize,
      maxGroupSize: course.maxGroupSize,
      description: course.description,
      status: status,
      allowCustomTopic: course.allowCustomTopic,
      milestones: course.milestones,
      createdAt: course.createdAt,
      enrolledMssv: course.enrolledMssv,
    );
  }

  // _buildMilestoneItem: dòng mốc thời gian với chấm tròn
  Widget _buildMilestoneItem(String week, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              week,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Chấm tròn làm điểm mốc timeline
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF0066CC),
              shape: BoxShape.circle,
            ),
          ),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

class _AddMilestoneDialog extends StatefulWidget {
  const _AddMilestoneDialog();

  @override
  State<_AddMilestoneDialog> createState() => _AddMilestoneDialogState();
}

class _AddMilestoneDialogState extends State<_AddMilestoneDialog> {
  final _formKey = GlobalKey<FormState>();
  final _weekController = TextEditingController();
  final _titleController = TextEditingController();

  @override
  void dispose() {
    _weekController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      CourseMilestoneModel(
        weekNumber: int.parse(_weekController.text.trim()),
        title: _titleController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Thêm mốc thời gian'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Text('Tuần'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _weekController,
                    decoration: const InputDecoration(
                      hintText: 'Nhập số',
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final week = int.tryParse(value?.trim() ?? '');
                      if (week == null || week < 1) return 'Nhập tuần hợp lệ';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Nội dung *'),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Bắt buộc' : null,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Hủy'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Lưu'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseStudentsTab extends StatefulWidget {
  final String courseId;

  const _CourseStudentsTab({required this.courseId});

  @override
  State<_CourseStudentsTab> createState() => _CourseStudentsTabState();
}

class _CourseStudentsTabState extends State<_CourseStudentsTab> {
  List<UserModel> _students = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final students = await CourseService.instance.getEnrolledStudents(
        widget.courseId,
      );
      students.sort((a, b) => a.mssv.compareTo(b.mssv));
      if (!mounted) return;
      setState(() {
        _students = students;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _students = [];
        _loading = false;
        _error = 'Không thể tải danh sách sinh viên.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));
    if (_students.isEmpty) {
      return const Center(child: Text('Chưa có sinh viên nào trong môn học.'));
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _students.length,
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
        itemBuilder: (context, index) {
          final student = _students[index];
          final title = student.displayName.isNotEmpty
              ? student.displayName
              : 'Chưa có hồ sơ';
          final subtitleParts = [
            if (student.mssv.isNotEmpty) student.mssv,
            if (student.className.isNotEmpty) 'Lớp ${student.className}',
            if (student.email.isNotEmpty) student.email,
          ];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: UserAvatarWidget(
              avatarUrl: student.avatarUrl,
              displayName: title,
              size: 42,
            ),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: Text(
              subtitleParts.isEmpty
                  ? 'Chưa có thông tin'
                  : subtitleParts.join(' • '),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'SV',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.green[700],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// _TopicsTab: tab danh sách đề tài — tạo TopicProvider cục bộ để tránh state collision
// Mỗi _TopicsTab có provider riêng, không ảnh hưởng nhau khi navigate giữa courses
class _TopicsTab extends StatelessWidget {
  final String courseId;
  final Map<String, String> lecturerNames;

  const _TopicsTab({
    super.key,
    required this.courseId,
    required this.lecturerNames,
  });

  @override
  Widget build(BuildContext context) {
    // ChangeNotifierProvider.value không dùng ở đây vì cần tạo mới cho từng course
    return ChangeNotifierProvider(
      create: (_) => TopicProvider()..load(courseId),
      child: Consumer<TopicProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return Center(child: Text(provider.error!));
          }
          if (provider.topics.isEmpty) {
            return const Center(child: Text('Chưa có đề tài nào.'));
          }
          return ListView.builder(
            itemCount: provider.topics.length,
            itemBuilder: (context, index) => TopicCardWidget(
              topic: provider.topics[index],
              onTap: () => Navigator.pushNamed(
                context,
                AppConstants.routeTopicDetail,
                arguments: provider.topics[index],
              ),
            ),
          );
        },
      ),
    );
  }
}

// _GroupsTab: tab danh sách nhóm đã đăng ký môn học này
class _GroupsTab extends StatefulWidget {
  final String courseId;
  const _GroupsTab({required this.courseId});

  @override
  State<_GroupsTab> createState() => _GroupsTabState();
}

class _GroupsTabState extends State<_GroupsTab> {
  List<GroupModel> _groups = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final groups = await GroupService.instance.getGroupsByCourseId(
        widget.courseId,
      );
      if (mounted) {
        setState(() {
          _groups = groups;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _groups = [];
          _loading = false;
          _error = 'Không thể tải danh sách nhóm.';
        });
      }
    }
  }

  void _showGroupInfoForNonMember(GroupModel g) async {
    final currentUserId = context.read<UserProvider>().currentUser?.id ?? '';
    final isMember = g.memberIds.contains(currentUserId);

    if (isMember) {
      Navigator.pushNamed(context, AppConstants.routeGroupDetail, arguments: g);
      return;
    }

    // Lấy tên các thành viên
    final memberNames = await UserService.instance.getUserNamesByIds(
      g.memberIds,
    );

    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(g.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.group_outlined, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text('${g.memberIds.length} thành viên'),
                ],
              ),
              const SizedBox(height: 12),
              StatusBadgeWidget(status: g.status),
              const SizedBox(height: 16),
              const Text(
                'Thành viên:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 8),
              ...memberNames.entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.blue[100],
                        child: Text(
                          e.value.isNotEmpty ? e.value[0] : '?',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.value,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Bạn không phải thành viên nhóm này.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));
    if (_groups.isEmpty) return const Center(child: Text('Chưa có nhóm nào.'));

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        itemCount: _groups.length,
        itemBuilder: (context, index) {
          final g = _groups[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(child: Text(g.name[0])),
              title: Text(
                g.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text('${g.memberCount} thành viên'),
              trailing: StatusBadgeWidget(status: g.status),
              onTap: () => _showGroupInfoForNonMember(g),
            ),
          );
        },
      ),
    );
  }
}
