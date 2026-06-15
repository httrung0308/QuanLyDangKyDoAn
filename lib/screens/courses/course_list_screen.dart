import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course_model.dart';
import '../../providers/course_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/user_service.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/course_card_widget.dart';
import '../../widgets/common/filter_chip_bar_widget.dart';
import '../../widgets/common/search_bar_widget.dart';
import '../../widgets/common/shimmer_loading_widget.dart';

// CourseListScreen: màn hình danh sách môn học với tìm kiếm và lọc
// StatefulWidget vì có 3 biến trạng thái: chế độ xem, bộ lọc, từ khóa tìm
class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  // _isGridView: true = hiện dạng lưới, false = hiện dạng danh sách
  bool _isGridView = false;
  // _selectedFilter: bộ lọc đang chọn ('Tất cả', 'Đang mở', 'Đã đóng')
  String _selectedFilter = 'Tất cả';
  // _searchQuery: từ khóa tìm kiếm hiện tại
  String _searchQuery = '';

  // Lưu tham chiếu provider và listener để cleanup đúng cách trong dispose()
  UserProvider? _userProviderRef;
  VoidCallback? _userLoadListener;

  // _lecturerNames: map từ lecturerId → displayName, fetch từ Firestore một lần
  Map<String, String> _lecturerNames = {};
  bool _loadingLecturers = false;

  static const _filters = ['Tất cả', 'Đang mở', 'Đã đóng'];

  @override
  void initState() {
    super.initState();
    // IndexedStack build tất cả tab cùng lúc, nên initState có thể chạy khi
    // UserProvider vẫn đang tải user từ Firestore (currentUser == null).
    // Nếu load courses khi user == null → mssv = null → lấy TẤT CẢ courses.
    // Khi refresh, user đã có → filter theo enrolledMssv → chính xác.
    // Fix: nếu UserProvider đang tải, chờ xong rồi mới load courses.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userProvider = context.read<UserProvider>();
      _userProviderRef = userProvider;
      if (!userProvider.isLoading) {
        _loadCourses(userProvider.currentUser);
      } else {
        // Đăng ký listener — sẽ tự xóa khi user load xong
        _userLoadListener = _handleUserProviderChange;
        userProvider.addListener(_handleUserProviderChange);
      }
    });
  }

  // Callback khi UserProvider thay đổi trạng thái
  void _handleUserProviderChange() {
    if (_userProviderRef == null || _userProviderRef!.isLoading) return;
    _userProviderRef!.removeListener(_handleUserProviderChange);
    _userLoadListener = null;
    if (mounted) {
      _loadCourses(_userProviderRef!.currentUser);
    }
  }

  // Load courses: sinh viên filter theo mssv, giảng viên/admin lấy tất cả
  Future<void> _loadCourses(dynamic currentUser) async {
    final mssv = currentUser?.role == 'student' ? currentUser?.mssv : null;
    await context.read<CourseProvider>().load(mssv: mssv);
    if (!mounted) return;
    // Sau khi load xong thì fetch tên giảng viên
    final courses = context.read<CourseProvider>().courses;
    _loadLecturerNames(courses);
  }

  // _loadLecturerNames: fetch tên giảng viên từ Firestore cho các môn học
  Future<void> _loadLecturerNames(List<CourseModel> courses) async {
    if (_loadingLecturers && _lecturerNames.isNotEmpty) return;
    if (courses.isEmpty) return;
    _loadingLecturers = true;
    final allIds = <String>{};
    for (final course in courses) {
      allIds.addAll(course.lecturerIds);
    }
    if (allIds.isEmpty) return;
    final names = await UserService.instance.getUserNamesByIds(allIds.toList());
    if (mounted) {
      setState(() => _lecturerNames = names);
      _loadingLecturers = false;
    }
  }

  String _getLecturerDisplayName(List<String> lecturerIds) {
    if (lecturerIds.isEmpty) return 'Chưa có giảng viên';
    return _lecturerNames[lecturerIds.first] ?? 'Giảng viên';
  }

  @override
  void dispose() {
    // Đảm bảo xóa listener nếu widget bị dispose trước khi user load xong
    if (_userLoadListener != null) {
      _userProviderRef?.removeListener(_userLoadListener!);
    }
    super.dispose();
  }

  // _applyFilters: lọc danh sách môn học theo bộ lọc và từ khóa
  List<CourseModel> _applyFilters(List<CourseModel> courses) {
    var list = courses;
    // Lọc theo trạng thái
    if (_selectedFilter == 'Đang mở') {
      list = list.where((c) => c.status == 'open').toList();
    } else if (_selectedFilter == 'Đã đóng') {
      list = list.where((c) => c.status != 'open').toList();
    }
    // Lọc theo từ khóa tìm kiếm
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where(
            (c) =>
                c.name.toLowerCase().contains(q) ||
                c.code.toLowerCase().contains(q),
          )
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Môn học'),
        actions: [
          // Nút chuyển đổi giữa dạng danh sách và dạng lưới
          IconButton(
            // Hiện icon tương ứng: nếu đang grid thì hiện list, ngược lại
            icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
            // setState: cập nhật trạng thái, Flutter sẽ rebuild widget
            onPressed: () => setState(() => _isGridView = !_isGridView),
            tooltip: _isGridView ? 'Danh sách' : 'Lưới',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            // SearchBarWidget: widget tùy chỉnh ô tìm kiếm
            // onChanged: callback khi người dùng gõ — cập nhật _searchQuery
            child: SearchBarWidget(
              hintText: 'Tìm môn học...',
              onChanged: (q) => setState(() => _searchQuery = q),
            ),
          ),
          const SizedBox(height: 8),
          // FilterChipBarWidget: hàng chip lọc ngang
          FilterChipBarWidget(
            options: _filters,
            selected: _selectedFilter,
            onSelected: (f) => setState(() => _selectedFilter = f),
          ),
          const SizedBox(height: 8),
          // Expanded: danh sách chiếm phần không gian còn lại
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  // _buildContent: đọc CourseProvider và hiển thị danh sách / loading / lỗi.
  // RefreshIndicator bọc toàn bộ content (kể cả empty state) để luôn kéo refresh được.
  Widget _buildContent() {
    return Consumer<CourseProvider>(
      builder: (context, provider, _) {
        // Hàm onRefresh dùng chung cho mọi trạng thái
        Future<void> onRefresh() async {
          final user = context.read<UserProvider>().currentUser;
          final mssv = user?.role == 'student' ? user?.mssv : null;
          await provider.load(mssv: mssv);
          // Reload lecturer names after refresh
          _loadingLecturers = false;
          _loadLecturerNames(provider.courses);
        }

        if (provider.isLoading) {
          return const ShimmerLoadingList(itemCount: 5, itemHeight: 100);
        }
        if (provider.error != null) {
          // Wrap error state với RefreshIndicator + scrollable để kéo refresh được
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: 300,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        provider.error!,
                        style: TextStyle(color: Colors.red[700]),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => _loadCourses(
                          context.read<UserProvider>().currentUser,
                        ),
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        final courses = _applyFilters(provider.courses);
        if (courses.isEmpty) {
          // Wrap empty state với RefreshIndicator + scrollable để kéo refresh được
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: const SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: 300,
                child: Center(child: Text('Không tìm thấy môn học.')),
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: _isGridView ? _buildGrid(courses) : _buildList(courses),
        );
      },
    );
  }

  // _buildList: danh sách môn học dọc (mặc định)
  Widget _buildList(List<CourseModel> courses) {
    // ListView.builder: tạo item theo yêu cầu (lazy loading), hiệu quả hơn ListView thường
    return ListView.builder(
      itemCount: courses.length,
      // itemBuilder: hàm tạo widget cho mỗi item, nhận (context, index)
      itemBuilder: (context, index) => CourseCardWidget(
        course: courses[index],
        lecturerName: _getLecturerDisplayName(courses[index].lecturerIds),
        onTap: () => Navigator.pushNamed(
          context,
          AppConstants.routeCourseDetail,
          arguments: courses[index],
        ),
      ),
    );
  }

  Widget _buildGrid(List<CourseModel> courses) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: courses.length,
      itemBuilder: (context, index) => CourseCardWidget(
        course: courses[index],
        lecturerName: _getLecturerDisplayName(courses[index].lecturerIds),
        onTap: () => Navigator.pushNamed(
          context,
          AppConstants.routeCourseDetail,
          arguments: courses[index],
        ),
      ),
    );
  }
}
