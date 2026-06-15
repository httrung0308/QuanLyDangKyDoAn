import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../utils/app_constants.dart';
import '../../services/admin_service.dart';
import '../../services/user_service.dart';
import '../../widgets/common/status_badge_widget.dart';
import '../../widgets/common/user_avatar_widget.dart';

// AdminUserListScreen: màn hình quản lý người dùng dành cho Admin
// Cho phép tìm kiếm, lọc theo vai trò và bật/tắt tài khoản
// StatefulWidget vì có _filter và _search thay đổi khi người dùng tương tác
class AdminUserListScreen extends StatefulWidget {
  const AdminUserListScreen({super.key});

  @override
  State<AdminUserListScreen> createState() => _AdminUserListScreenState();
}

class _AdminUserListScreenState extends State<AdminUserListScreen> {
  // _filter: bộ lọc vai trò hiện tại ('all', 'student', 'lecturer', 'admin', 'disabled')
  String _filter = 'all';
  // _search: từ khóa tìm kiếm theo tên hoặc email
  String _search = '';
  bool _isLoading = true;
  String? _error;
  List<UserModel> _users = [];
  final Set<String> _savingUserIds = {};

  // _filtered: getter tính toán danh sách user sau khi lọc và tìm kiếm
  // Getter tự động tính lại mỗi khi được truy cập sau setState
  List<UserModel> get _filtered {
    var list = _users.where((u) {
      // matchSearch: kiểm tra tên hoặc email chứa từ khóa tìm kiếm
      final matchSearch =
          _search.isEmpty ||
          u.displayName.toLowerCase().contains(_search.toLowerCase()) ||
          u.email.toLowerCase().contains(_search.toLowerCase());
      // matchRole: kiểm tra vai trò khớp với bộ lọc
      // 'disabled': lọc user bị vô hiệu hóa (isActive = false)
      final matchRole =
          _filter == 'all' ||
          (_filter == 'disabled' ? !u.isActive : u.role == _filter);
      // Chỉ giữ lại user khớp cả hai điều kiện
      return matchSearch && matchRole;
    }).toList();
    return list;
  }

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final page = await UserService.instance.listByRole(size: 100);
      if (!mounted) return;
      setState(() => _users = page.content);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Không thể tải danh sách người dùng');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _setUserActive(UserModel user, bool isActive) async {
    if (_savingUserIds.contains(user.id)) return;
    final oldValue = user.isActive;
    setState(() {
      _savingUserIds.add(user.id);
      user.isActive = isActive;
    });
    try {
      await AdminService.instance.disableUser(user.id, !isActive);
    } catch (e) {
      if (!mounted) return;
      setState(() => user.isActive = oldValue);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi cập nhật tài khoản: $e')));
    } finally {
      if (mounted) {
        setState(() => _savingUserIds.remove(user.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = _filtered;

    return Scaffold(
      appBar: AppBar(
        // Hiện tổng số người dùng trong tiêu đề
        title: Text('Quản lý người dùng (${_users.length})'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            onPressed: _isLoading ? null : _loadUsers,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // Ô tìm kiếm
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Tìm kiếm theo tên, email...',
                prefixIcon: Icon(Icons.search),
                // isDense: true — thu nhỏ chiều cao TextField
                isDense: true,
              ),
              // onChanged: cập nhật _search mỗi khi người dùng gõ
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          // Hàng chip lọc theo vai trò
          _buildFilterChips(),
          // Expanded: danh sách chiếm phần không gian còn lại
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(child: Text(_error!))
                : users.isEmpty
                ? const Center(child: Text('Không tìm thấy người dùng'))
                // ListView.separated: danh sách với Divider giữa các item
                : ListView.separated(
                    itemCount: users.length,
                    // Divider thụt lề 72px (không che avatar bên trái)
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, indent: 72),
                    itemBuilder: (_, i) => _buildUserTile(users[i]),
                  ),
          ),
        ],
      ),
    );
  }

  // _buildFilterChips: hàng FilterChip cuộn ngang để lọc theo vai trò
  Widget _buildFilterChips() {
    // Record type (Dart 3): (value, label) — cặp giá trị ngắn gọn
    final chips = [
      ('all', 'Tất cả'),
      ('student', 'Sinh viên'),
      ('lecturer', 'Giảng viên'),
      ('admin', 'Admin'),
      ('disabled', 'Banned'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      // SingleChildScrollView ngang: cuộn chip khi không đủ chỗ
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          // .map(): chuyển mỗi chip record thành FilterChip widget
          children: chips.map((e) {
            final selected =
                _filter == e.$1; // e.$1: truy cập phần tử thứ 1 của record
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              // FilterChip: chip có thể chọn/bỏ chọn
              child: FilterChip(
                label: Text(e.$2), // e.$2: label của chip
                selected: selected, // true = chip đang được chọn (highlighted)
                // onSelected: callback khi chip được nhấn
                // _: bỏ qua tham số bool isSelected (không cần)
                onSelected: (_) => setState(() => _filter = e.$1),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // _buildUserTile: tile hiển thị một người dùng với avatar, tên, badge và Switch
  Widget _buildUserTile(UserModel user) {
    return ListTile(
      onTap: () => Navigator.pushNamed(
        context,
        AppConstants.routeAdminUserDetail,
        arguments: user, // truyền user object sang màn chi tiết
      ).then((_) => _loadUsers()),
      // UserAvatarWidget: avatar hình tròn kích thước 42px
      leading: UserAvatarWidget(
        avatarUrl: user.avatarUrl,
        displayName: user.displayName,
        size: 42,
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              user.displayName,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          // StatusBadgeWidget: badge vai trò (student/lecturer/admin)
          StatusBadgeWidget(status: user.role),
        ],
      ),
      subtitle: Text(
        user.email,
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
      ),
      // Switch: toggle bật/tắt tài khoản ngay trên danh sách
      trailing: Switch(
        value: user.isActive, // trạng thái hiện tại
        // onChanged: cập nhật isActive và rebuild
        onChanged: _savingUserIds.contains(user.id)
            ? null
            : (v) => _setUserActive(user, v),
      ),
    );
  }
}
