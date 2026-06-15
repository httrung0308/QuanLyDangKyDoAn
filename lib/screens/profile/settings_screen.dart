import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/messaging_service.dart';
import '../../utils/app_constants.dart';

// SettingsScreen: màn hình cài đặt ứng dụng
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // _pushNotifications: trạng thái bật/tắt thông báo đẩy
  bool _pushNotifications = true;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _loadPushPreference();
  }

  Future<void> _loadPushPreference() async {
    final enabled = await MessagingService.instance.isPushEnabled();
    if (mounted) setState(() => _pushNotifications = enabled);
  }

  Future<void> _setPushNotifications(bool enabled) async {
    await MessagingService.instance.setPushEnabled(enabled);
    if (mounted) setState(() => _pushNotifications = enabled);
  }

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn chắc chắn muốn đăng xuất?'),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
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
                  onPressed: _loggingOut
                      ? null
                      : () async {
                          Navigator.pop(ctx);
                          setState(() => _loggingOut = true);
                          try {
                            await context.read<UserProvider>().signOut();
                            if (mounted) {
                              Navigator.of(context).pushNamedAndRemoveUntil(
                                AppConstants.routeLogin,
                                (route) => false,
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _loggingOut = false);
                          }
                        },
                  child: _loggingOut
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Đăng xuất'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        children: [
          const _SectionHeader('Giao diện'),
          _ThemeSelector(
            value: themeProvider.themeMode,
            onChanged: themeProvider.setThemeMode,
          ),
          const Divider(),
          const _SectionHeader('Thông báo'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Thông báo push'),
            subtitle: const Text('Nhận thông báo trên thiết bị'),
            value: _pushNotifications,
            onChanged: _setPushNotifications,
          ),
          const Divider(),
          const _SectionHeader('Tài khoản'),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Đổi mật khẩu'),
            subtitle: const Text('Cập nhật mật khẩu đăng nhập'),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () => Navigator.pushNamed(
              context,
              AppConstants.routeChangePassword,
              arguments: true,
            ),
          ),
          const Divider(),
          const _SectionHeader('Ứng dụng'),
          ListTile(
            leading: const Icon(Icons.language_outlined),
            title: const Text('Ngôn ngữ'),
            trailing: Text(
              'Tiếng Việt',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Phiên bản'),
            trailing: Text(
              '1.0.0',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Giới thiệu ứng dụng'),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: AppConstants.appName,
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2025 HUIT',
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
            onTap: _confirmLogout,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  const _ThemeSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ThemeOption(
            label: 'Sáng',
            icon: Icons.light_mode_outlined,
            groupValue: value,
            themeMode: ThemeMode.light,
            onChanged: onChanged,
          ),
          const SizedBox(height: 4),
          _ThemeOption(
            label: 'Tối',
            icon: Icons.dark_mode_outlined,
            groupValue: value,
            themeMode: ThemeMode.dark,
            onChanged: onChanged,
          ),
          const SizedBox(height: 4),
          _ThemeOption(
            label: 'Hệ thống',
            icon: Icons.settings_suggest_outlined,
            groupValue: value,
            themeMode: ThemeMode.system,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final ThemeMode groupValue;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChanged;

  const _ThemeOption({
    required this.label,
    required this.icon,
    required this.groupValue,
    required this.themeMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = groupValue == themeMode;
    return InkWell(
      onTap: () => onChanged(themeMode),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer.withAlpha(80)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).dividerColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).textTheme.bodyMedium?.color,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
            const Spacer(),
            // ignore: deprecated_member_use
            Radio<ThemeMode>(
              value: themeMode,
              // ignore: deprecated_member_use
              groupValue: groupValue,
              // ignore: deprecated_member_use
              onChanged: (v) => onChanged(themeMode),
            ),
          ],
        ),
      ),
    );
  }
}
