import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/status_badge_widget.dart';
import '../../widgets/common/user_avatar_widget.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();

    if (provider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = provider.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Không thể tải thông tin người dùng')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: ListView(
        children: [
          _buildGradientHeader(context, user, provider),
          const SizedBox(height: 8),
          _buildMenuSection(context),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildGradientHeader(
    BuildContext context,
    UserModel user,
    UserProvider provider,
  ) {
    final mssv = user.isStudent ? user.mssv : '';
    final isLecturer = user.isLecturer;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryDark,
            AppTheme.primaryColor,
            Color(0xFF1976D2),
          ],
          stops: [0.0, 0.6, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 28),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(40),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: UserAvatarWidget(
                      displayName: user.displayName,
                      avatarUrl: user.avatarUrl,
                      size: 84,
                      backgroundColor: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user.displayName,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: GoogleFonts.inter(
                      color: Colors.white.withAlpha(190),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      StatusBadgeWidget(status: user.role),
                      if (mssv.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(30),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'MSSV: $mssv',
                            style: GoogleFonts.inter(
                              color: Colors.white.withAlpha(220),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  // Chỉ hiển thị stats cho sinh viên, không hiển thị cho giảng viên
                  if (!isLecturer) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(25),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _statItem('${provider.groupCount}', 'Nhóm'),
                          _verticalDivider(),
                          _statItem('${provider.friendCount}', 'Bạn bè'),
                          _verticalDivider(),
                          _statItem('0', 'Đề tài'),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.inter(
            color: Colors.white.withAlpha(180),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(height: 32, width: 1, color: Colors.white.withAlpha(50));
  }

  Widget _buildMenuSection(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final isLecturer = user?.isLecturer ?? false;

    final items = <_MenuItem>[
      _MenuItem(
        Icons.edit_outlined,
        'Chỉnh sửa hồ sơ',
        AppConstants.routeEditProfile,
      ),
      // Chỉ hiển thị Bạn bè và Đánh giá đồng đội cho sinh viên
      if (!isLecturer) ...[
        _MenuItem(
          Icons.people_outline_rounded,
          'Bạn bè',
          AppConstants.routeFriendList,
        ),
        _MenuItem(
          Icons.star_outline_rounded,
          'Đánh giá đồng đội',
          AppConstants.routePeerReview,
        ),
      ],
      _MenuItem(Icons.settings_outlined, 'Cài đặt', AppConstants.routeSettings),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _buildMenuItem(context, items[i]),
            if (i < items.length - 1) const Divider(height: 1, indent: 56),
          ],
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, _MenuItem item) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, item.route),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.icon, color: AppTheme.primaryColor, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.label,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppTheme.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String route;
  const _MenuItem(this.icon, this.label, this.route);
}
