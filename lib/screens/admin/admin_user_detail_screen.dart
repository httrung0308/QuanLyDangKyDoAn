import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/admin_service.dart';
import '../../widgets/common/status_badge_widget.dart';
import '../../widgets/common/user_avatar_widget.dart';

// AdminUserDetailScreen: màn hình chi tiết một người dùng dành cho Admin
// StatefulWidget vì _isActive thay đổi khi Admin bật/tắt tài khoản
class AdminUserDetailScreen extends StatefulWidget {
  // user: nullable — nếu không truyền sẽ dùng mock data mặc định
  final UserModel? user;

  const AdminUserDetailScreen({super.key, this.user});

  @override
  State<AdminUserDetailScreen> createState() => _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends State<AdminUserDetailScreen> {
  // _isActive: trạng thái tài khoản cục bộ (có thể thay đổi trong màn này)
  // late: sẽ được khởi tạo trong initState từ _user.isActive
  late bool _isActive;
  bool _isSaving = false;

  UserModel? get _user => widget.user;

  // @override initState: khởi tạo _isActive từ trạng thái ban đầu của user
  @override
  void initState() {
    super.initState();
    _isActive = _user?.isActive ?? false;
  }

  // _toggleActive: bật/tắt trạng thái tài khoản và hiện SnackBar thông báo
  Future<void> _toggleActive() async {
    final user = _user;
    if (user == null || _isSaving) return;
    final nextValue = !_isActive;
    setState(() {
      _isSaving = true;
      _isActive = nextValue;
    });
    try {
      await AdminService.instance.disableUser(user.id, !nextValue);
      user.isActive = nextValue;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nextValue
                ? 'Đã kích hoạt tài khoản ${user.displayName}'
                : 'Đã vô hiệu hóa tài khoản ${user.displayName}',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isActive = !nextValue);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi cập nhật tài khoản: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy người dùng')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(user.displayName)),
      // ListView: cuộn được nếu nội dung dài
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeader(user), // avatar + tên + badge
          const SizedBox(height: 16),
          _buildSection('Thông tin cơ bản', _buildBasicInfo(user)),
          const SizedBox(height: 12),
          _buildSection('Trạng thái tài khoản', _buildStatusSection(user)),
          // Chỉ hiện section thông tin sinh viên nếu user là sinh viên
          // if...[...]: spread operator thêm widget có điều kiện
          if (user.isStudent) ...[
            const SizedBox(height: 12),
            _buildSection('Thông tin sinh viên', _buildStudentInfo(user)),
          ],
          const SizedBox(height: 24),
          _buildActions(user), // nút bật/tắt + phê duyệt
        ],
      ),
    );
  }

  // _buildHeader: phần đầu với avatar tròn lớn, tên và badge vai trò
  Widget _buildHeader(UserModel user) {
    return Center(
      child: Column(
        children: [
          // UserAvatarWidget: avatar size 72 (đường kính 72px)
          UserAvatarWidget(
            avatarUrl: user.avatarUrl,
            displayName: user.displayName,
            size: 72,
          ),
          const SizedBox(height: 8),
          Text(
            user.displayName,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          // StatusBadgeWidget: badge màu tương ứng với vai trò
          StatusBadgeWidget(status: user.role),
        ],
      ),
    );
  }

  // _buildSection: Card bọc một nhóm thông tin với tiêu đề
  Widget _buildSection(String title, Widget content) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 12),
            content, // nội dung được truyền vào từ bên ngoài
          ],
        ),
      ),
    );
  }

  // _buildBasicInfo: các dòng thông tin cơ bản (email, điện thoại, khoa)
  Widget _buildBasicInfo(UserModel user) {
    return Column(
      children: [
        _infoRow('Email', user.email),
        // Toán tử 3 ngôi: hiện '—' nếu phone rỗng
        _infoRow('Số điện thoại', user.phone.isNotEmpty ? user.phone : '—'),
        _infoRow('Khoa', user.faculty.isNotEmpty ? user.faculty : '—'),
      ],
    );
  }

  // _buildStatusSection: hàng trạng thái + Switch bật/tắt tài khoản
  Widget _buildStatusSection(UserModel user) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                // Màu chữ thay đổi theo trạng thái: xanh = active, đỏ = disabled
                _isActive ? 'Đang hoạt động' : 'Đã vô hiệu hóa',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _isActive ? Colors.green : Colors.red,
                ),
              ),
              Text(
                'Ngày tạo: 01/01/2026',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        // Switch: toggle bật/tắt; _ bỏ qua tham số bool value mới
        Switch(
          value: _isActive,
          onChanged: _isSaving ? null : (_) => _toggleActive(),
        ),
      ],
    );
  }

  // _buildStudentInfo: thông tin đặc thù sinh viên (MSSV, lớp, niên khóa, ngày sinh)
  Widget _buildStudentInfo(UserModel user) {
    return Column(
      children: [
        _infoRow('MSSV', user.mssv),
        _infoRow('Lớp', user.className),
        _infoRow('Niên khóa', user.academicYear),
        _infoRow('Ngày sinh', user.dateOfBirth),
      ],
    );
  }

  // _buildActions: các nút hành động (vô hiệu hóa/kích hoạt, phê duyệt giảng viên)
  Widget _buildActions(UserModel user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Nút chính: màu đỏ khi active (vô hiệu hóa), xanh khi inactive (kích hoạt)
        ElevatedButton.icon(
          onPressed: _isSaving ? null : _toggleActive,
          icon: Icon(_isActive ? Icons.block : Icons.check_circle_outline),
          label: Text(
            _isActive ? 'Vô hiệu hóa tài khoản' : 'Kích hoạt tài khoản',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _isActive ? Colors.red : Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
        // Chỉ hiện nút phê duyệt nếu user là giảng viên
        if (user.isLecturer) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã phê duyệt tài khoản giảng viên'),
                ),
              );
            },
            icon: const Icon(Icons.verified_outlined),
            label: const Text('Phê duyệt tài khoản'),
          ),
        ],
      ],
    );
  }

  // _infoRow: dòng thông tin gồm nhãn (cột cố định 110px) và giá trị
  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SizedBox cố định 110px để các nhãn căn thẳng hàng
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ),
          // Expanded: giá trị chiếm phần còn lại, tránh tràn
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
