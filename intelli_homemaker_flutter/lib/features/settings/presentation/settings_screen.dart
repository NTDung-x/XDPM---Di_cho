import 'package:flutter/material.dart';

import '../../../client.dart';
import '../application/recipes_controller.dart';
import '../application/settings_controller.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.settingsController,
    this.recipesController,
  });

  // Retained for source compatibility; profile and recipe entry points moved
  // to Personal and Share destinations.
  final SettingsController? settingsController;
  final RecipesController? recipesController;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _soundEnabled = true;

  void _showNotConnected(String feature) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(feature),
        content: const Text(
          'Mục này đang ở chế độ giao diện demo, chưa kết nối dịch vụ tài khoản.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất khỏi thiết bị này không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await defaultAuthClient.signOutDevice();
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Không thể đăng xuất. Vui lòng thử lại.'),
                    ),
                  );
                }
              }
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cài đặt')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      children: [
        _SettingsGroup(
          title: 'Chung',
          children: [
            _SettingsTile(
              icon: Icons.language_outlined,
              title: 'Ngôn ngữ',
              subtitle: 'Tiếng Việt',
              onTap: () => _showNotConnected('Ngôn ngữ'),
            ),
            _SettingsTile(
              icon: Icons.palette_outlined,
              title: 'Giao diện',
              subtitle: 'Theo theme hiện tại',
              onTap: () => _showNotConnected('Giao diện'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _SettingsGroup(
          title: 'Âm thanh',
          children: [
            SwitchListTile.adaptive(
              secondary: const Icon(Icons.volume_up_outlined),
              title: const Text('Âm thanh thao tác'),
              subtitle: const Text(
                'Tùy chọn demo, chỉ lưu trong phiên hiện tại',
              ),
              value: _soundEnabled,
              onChanged: (enabled) => setState(() => _soundEnabled = enabled),
              activeTrackColor: AppColors.primary,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _SettingsGroup(
          title: 'Tài khoản',
          children: [
            _SettingsTile(
              icon: Icons.lock_outline,
              title: 'Đổi mật khẩu',
              onTap: () => _showNotConnected('Đổi mật khẩu'),
            ),
            _SettingsTile(
              icon: Icons.link_outlined,
              title: 'Liên kết tài khoản',
              onTap: () => _showNotConnected('Liên kết tài khoản'),
            ),
            _SettingsTile(
              icon: Icons.person_remove_outlined,
              title: 'Xóa tài khoản',
              titleColor: AppColors.danger,
              onTap: () => _showNotConnected('Xóa tài khoản'),
            ),
            _SettingsTile(
              icon: Icons.logout_rounded,
              title: 'Đăng xuất',
              titleColor: AppColors.danger,
              onTap: _confirmSignOut,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _SettingsGroup(
          title: 'Hỗ trợ',
          children: [
            _SettingsTile(
              icon: Icons.support_agent_outlined,
              title: 'Chăm sóc khách hàng',
              onTap: () => _showNotConnected('Chăm sóc khách hàng'),
            ),
            _SettingsTile(
              icon: Icons.info_outline,
              title: 'Về Intelli Homemaker',
              onTap: () => _showNotConnected('Về Intelli Homemaker'),
            ),
          ],
        ),
      ],
    ),
  );
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.xs,
          bottom: AppSpacing.xs,
        ),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      Card(
        child: Column(
          children: [
            for (var index = 0; index < children.length; index++) ...[
              children[index],
              if (index < children.length - 1)
                const Divider(height: 1, indent: 56),
            ],
          ],
        ),
      ),
    ],
  );
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 56,
    leading: Icon(icon, color: titleColor ?? AppColors.textSecondary),
    title: Text(title, style: TextStyle(color: titleColor)),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}
