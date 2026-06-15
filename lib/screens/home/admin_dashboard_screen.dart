import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/stat_card_widget.dart';

// AdminDashboardScreen: bảng điều khiển dành cho Admin
// Hiển thị thống kê tổng quan, biểu đồ và hoạt động gần đây
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AdminProvider>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bảng điều khiển'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<AdminProvider>().reload(),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _buildStatsGrid(),
            _buildSectionHeader('Thống kê đăng ký nhóm'),
            _buildPieChart(),
            _buildSectionHeader('Hoạt động gần đây'),
            _buildActivityList(),
            _buildSectionHeader('Hành động nhanh'),
            _buildQuickActions(),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext ctx) {
    showDialog<void>(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Đăng xuất ?'),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Hủy'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    Navigator.pop(dialogCtx);
                    await ctx.read<UserProvider>().signOut();
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pushNamedAndRemoveUntil(
                      AppConstants.routeLogin,
                      (route) => false,
                    );
                  },
                  child: const Text('Đăng xuất'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    final adminProvider = context.watch<AdminProvider>();
    final stats = adminProvider.stats;
    if (adminProvider.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingStandard),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.6,
        children: [
          StatCardWidget(
            icon: Icons.person_outlined,
            count: '${stats.studentCount}',
            label: 'Sinh viên',
            color: AppTheme.primaryColor,
          ),
          StatCardWidget(
            icon: Icons.school_outlined,
            count: '${stats.lecturerCount}',
            label: 'Giảng viên',
            color: AppTheme.secondaryColor,
          ),
          StatCardWidget(
            icon: Icons.library_books_outlined,
            count: '${stats.courseCount}',
            label: 'Môn học',
            color: AppTheme.tertiaryColor,
          ),
          StatCardWidget(
            icon: Icons.pending_outlined,
            count: '${stats.pendingCount}',
            label: 'Chờ duyệt',
            color: AppTheme.errorColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildPieChart() {
    final adminProvider = context.watch<AdminProvider>();
    final stats = adminProvider.stats;
    final total = stats.registeredCount + stats.unregisteredCount;
    final registeredPct = total > 0
        ? (stats.registeredCount / total * 100)
        : 0.0;
    final unregisteredPct = total > 0
        ? (stats.unregisteredCount / total * 100)
        : 0.0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: registeredPct > 0 ? registeredPct : 0.001,
                      title: '${registeredPct.toStringAsFixed(0)}%',
                      color: AppTheme.secondaryColor,
                      radius: 60,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    PieChartSectionData(
                      value: unregisteredPct > 0 ? unregisteredPct : 0.001,
                      title: '${unregisteredPct.toStringAsFixed(0)}%',
                      color: Colors.grey[300]!,
                      radius: 60,
                      titleStyle: TextStyle(
                        color: Colors.grey[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegend(
                  AppTheme.secondaryColor,
                  'Đã đăng ký (${stats.registeredCount})',
                ),
                const SizedBox(width: 24),
                _buildLegend(
                  Colors.grey[300]!,
                  'Chưa đăng ký (${stats.unregisteredCount})',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildActivityList() {
    final activities = [
      _ActivityItem(
        icon: Icons.check_circle_outline,
        color: AppTheme.secondaryColor,
        title: 'Hệ thống hoạt động',
        subtitle: 'Thống kê cập nhật theo thời gian thực',
        time: 'Hiện tại',
      ),
      _ActivityItem(
        icon: Icons.group_add_outlined,
        color: AppTheme.primaryColor,
        title: 'Quản lý người dùng',
        subtitle: 'Xem danh sách sinh viên và giảng viên',
        time: '—',
      ),
      _ActivityItem(
        icon: Icons.library_books_outlined,
        color: AppTheme.tertiaryColor,
        title: 'Quản lý môn học',
        subtitle: 'Thêm/sửa/xóa môn học và đề tài',
        time: '—',
      ),
    ];
    return Column(
      children: activities.map((a) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: a.color.withAlpha(25),
              child: Icon(a.icon, color: a.color, size: 20),
            ),
            title: Text(
              a.title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: Text(
              a.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(
              a.time,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppConstants.routeAdminUsers,
                  ),
                  icon: const Icon(Icons.manage_accounts_outlined),
                  label: const Text('Người dùng'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppConstants.routeAdminCourses,
                  ),
                  icon: const Icon(Icons.library_books_outlined),
                  label: const Text('Môn học'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => Navigator.pushNamed(
                context,
                AppConstants.routeCreateLecturer,
              ),
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Tạo tài khoản giảng viên'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;

  _ActivityItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
  });
}
