import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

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

  void _showLanguageSelector() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Chọn ngôn ngữ'),
        children: [
          ListTile(
            leading: const Icon(Icons.check, color: AppColors.primary),
            title: const Text('Tiếng Việt'),
            subtitle: const Text('Mặc định'),
            onTap: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã chọn Tiếng Việt làm ngôn ngữ hiển thị.'),
                ),
              );
            },
          ),
          ListTile(
            leading: const SizedBox(width: 24),
            title: const Text('English (US)'),
            subtitle: const Text('Sắp ra mắt'),
            onTap: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ngôn ngữ Tiếng Anh đang được phát triển.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showThemeSelector() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Giao diện ứng dụng'),
        children: [
          ListTile(
            leading: const Icon(Icons.brightness_auto_outlined),
            title: const Text('Theo hệ thống'),
            subtitle: const Text('Tự động theo cài đặt thiết bị'),
            trailing: const Icon(Icons.check, color: AppColors.primary),
            onTap: () => Navigator.pop(dialogContext),
          ),
          ListTile(
            leading: const Icon(Icons.light_mode_outlined),
            title: const Text('Chế độ sáng (Light)'),
            onTap: () => Navigator.pop(dialogContext),
          ),
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: const Text('Chế độ tối (Dark)'),
            onTap: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    );
  }

  void _showAccountLinking() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => FutureBuilder(
        future: client.userProfile.get(),
        builder: (context, snapshot) {
          final email = snapshot.data?.email ?? 'Tài khoản chính';
          return AlertDialog(
            title: const Text('Liên kết tài khoản'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.email_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Email & Mật khẩu'),
                  subtitle: Text(email),
                  trailing: const Chip(
                    label: Text('Đã kết nối', style: TextStyle(fontSize: 11)),
                    backgroundColor: AppColors.successContainer,
                  ),
                ),
                const Divider(),
                const ListTile(
                  leading: Icon(
                    Icons.g_mobiledata,
                    color: AppColors.textSecondary,
                    size: 32,
                  ),
                  title: Text('Google'),
                  subtitle: Text('Chưa liên kết'),
                  trailing: Chip(
                    label: Text('Sắp hỗ trợ', style: TextStyle(fontSize: 11)),
                  ),
                ),
                const ListTile(
                  leading: Icon(Icons.apple, color: AppColors.textSecondary),
                  title: Text('Apple ID'),
                  subtitle: Text('Chưa liên kết'),
                  trailing: Chip(
                    label: Text('Sắp hỗ trợ', style: TextStyle(fontSize: 11)),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Đóng'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openChangePassword() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        int step = 0;
        bool isLoading = false;
        String? error;
        UuidValue? requestId;
        final emailCtrl = TextEditingController();
        final codeCtrl = TextEditingController();
        final newPassCtrl = TextEditingController();
        final confirmPassCtrl = TextEditingController();
        bool obscurePass = true;

        client.userProfile
            .get()
            .then((profile) {
              if (profile.email != null && emailCtrl.text.isEmpty) {
                emailCtrl.text = profile.email!;
              }
            })
            .catchError((_) {});

        return StatefulBuilder(
          builder: (sbContext, setDialogState) => AlertDialog(
            title: Text(step == 0 ? 'Đổi mật khẩu' : 'Xác thực & Mật khẩu mới'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.dangerContainer,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: Text(
                        error!,
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                  if (step == 0) ...[
                    const Text(
                      'Hệ thống sẽ gửi mã xác minh gồm 6 chữ số tới email của bạn để đổi mật khẩu.',
                      style: TextStyle(height: 1.4),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email tài khoản',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                  ] else ...[
                    TextField(
                      controller: codeCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Mã xác minh (OTP)',
                        prefixIcon: Icon(Icons.verified_user_outlined),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: newPassCtrl,
                      obscureText: obscurePass,
                      decoration: InputDecoration(
                        labelText: 'Mật khẩu mới (tối thiểu 8 ký tự)',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePass
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () => setDialogState(
                            () => obscurePass = !obscurePass,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: confirmPassCtrl,
                      obscureText: obscurePass,
                      decoration: const InputDecoration(
                        labelText: 'Xác nhận mật khẩu mới',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isLoading
                    ? null
                    : () => Navigator.pop(dialogContext),
                child: const Text('Hủy'),
              ),
              FilledButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        if (step == 0) {
                          final email = emailCtrl.text.trim();
                          if (email.isEmpty || !email.contains('@')) {
                            setDialogState(
                              () => error = 'Vui lòng nhập email hợp lệ.',
                            );
                            return;
                          }
                          setDialogState(() {
                            isLoading = true;
                            error = null;
                          });
                          try {
                            final req = await client.emailIdp
                                .startPasswordReset(email: email);
                            setDialogState(() {
                              requestId = req;
                              step = 1;
                              isLoading = false;
                            });
                          } catch (e) {
                            setDialogState(() {
                              isLoading = false;
                              error =
                                  'Không thể gửi mã xác nhận. Vui lòng kiểm tra lại email.';
                            });
                          }
                        } else {
                          final code = codeCtrl.text.trim();
                          final newPass = newPassCtrl.text;
                          final confirmPass = confirmPassCtrl.text;
                          if (code.isEmpty) {
                            setDialogState(
                              () => error = 'Vui lòng nhập mã xác minh.',
                            );
                            return;
                          }
                          if (newPass.length < 8) {
                            setDialogState(
                              () => error =
                                  'Mật khẩu mới phải có ít nhất 8 ký tự.',
                            );
                            return;
                          }
                          if (newPass != confirmPass) {
                            setDialogState(
                              () => error = 'Mật khẩu xác nhận không khớp.',
                            );
                            return;
                          }
                          setDialogState(() {
                            isLoading = true;
                            error = null;
                          });
                          try {
                            final token = await client.emailIdp
                                .verifyPasswordResetCode(
                                  passwordResetRequestId: requestId!,
                                  verificationCode: code,
                                );
                            await client.emailIdp.finishPasswordReset(
                              finishPasswordResetToken: token,
                              newPassword: newPass,
                            );
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Đổi mật khẩu thành công!'),
                                ),
                              );
                            }
                          } catch (e) {
                            setDialogState(() {
                              isLoading = false;
                              error =
                                  'Mã xác minh không chính xác hoặc đã hết hạn.';
                            });
                          }
                        }
                      },
                child: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(step == 0 ? 'Gửi mã xác nhận' : 'Cập nhật mật khẩu'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteAccount() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        bool isDeleting = false;
        String? errorMessage;

        return StatefulBuilder(
          builder: (sbContext, setDialogState) => AlertDialog(
            icon: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.danger,
              size: 44,
            ),
            title: const Text(
              'Xóa tài khoản vĩnh viễn',
              style: TextStyle(color: AppColors.danger),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hành động này sẽ xóa toàn bộ hồ sơ cá nhân của bạn vĩnh viễn và không thể khôi phục.',
                    style: TextStyle(height: 1.4),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'Lưu ý: Nếu bạn đang là trưởng nhóm của bất kỳ gia đình nào, bạn phải chuyển giao quyền trưởng nhóm hoặc giải tán nhóm trước khi thực hiện xóa tài khoản.',
                    style: TextStyle(
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: AppColors.danger,
                    ),
                  ),
                  if (errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.dangerContainer,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: Text(
                        errorMessage!,
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isDeleting
                    ? null
                    : () => Navigator.pop(dialogContext),
                child: const Text('Hủy'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                ),
                onPressed: isDeleting
                    ? null
                    : () async {
                        setDialogState(() {
                          isDeleting = true;
                          errorMessage = null;
                        });
                        try {
                          await client.userProfile.deleteMe();
                          await defaultAuthClient.signOutDevice();
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Tài khoản đã được xóa thành công.',
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          setDialogState(() {
                            isDeleting = false;
                            final msg = e.toString().toLowerCase();
                            if (msg.contains('trưởng nhóm') ||
                                msg.contains('conflict') ||
                                msg.contains('owner') ||
                                msg.contains('gia đình')) {
                              errorMessage =
                                  'Không thể xóa: Bạn đang là trưởng nhóm của một gia đình. Vui lòng chuyển giao quyền trưởng nhóm hoặc giải tán nhóm trước.';
                            } else {
                              errorMessage =
                                  'Không thể xóa tài khoản. Vui lòng thử lại sau.';
                            }
                          });
                        }
                      },
                child: isDeleting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Xác nhận xóa'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSupportInfo() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Chăm sóc khách hàng'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nếu bạn gặp sự cố hoặc cần hỗ trợ khi sử dụng Intelli Homemaker, vui lòng liên hệ qua các kênh:',
              style: TextStyle(height: 1.4),
            ),
            SizedBox(height: AppSpacing.md),
            ListTile(
              dense: true,
              leading: Icon(
                Icons.phone_in_talk_outlined,
                color: AppColors.primary,
              ),
              title: Text('1900 6868'),
              subtitle: Text('Hỗ trợ 8:00 - 18:00 các ngày trong tuần'),
            ),
            ListTile(
              dense: true,
              leading: Icon(Icons.email_outlined, color: AppColors.primary),
              title: Text('support@intellihomemaker.app'),
              subtitle: Text('Phản hồi trong vòng 24 giờ làm việc'),
            ),
          ],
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

  void _showAboutApp() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Về Intelli Homemaker'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Intelli Homemaker là ứng dụng quản lý gia đình thông minh, giúp các thành viên tổ chức cuộc sống gia đình một cách khoa học, tiết kiệm thời gian và gắn kết hơn.',
              style: TextStyle(height: 1.4),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              '• Phiên bản: 1.0.0\n• Đồ án môn học: IT4788 - Phát triển ứng dụng đa nền tảng\n• Công nghệ: Flutter + Serverpod',
              style: TextStyle(height: 1.5, color: AppColors.textSecondary),
            ),
          ],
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
              onTap: _showLanguageSelector,
            ),
            _SettingsTile(
              icon: Icons.palette_outlined,
              title: 'Giao diện',
              subtitle: 'Theo theme hiện tại',
              onTap: _showThemeSelector,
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
                'Bật hoặc tắt âm thanh khi thực hiện thao tác',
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
              onTap: _openChangePassword,
            ),
            _SettingsTile(
              icon: Icons.link_outlined,
              title: 'Liên kết tài khoản',
              onTap: _showAccountLinking,
            ),
            _SettingsTile(
              icon: Icons.person_remove_outlined,
              title: 'Xóa tài khoản',
              titleColor: AppColors.danger,
              onTap: _confirmDeleteAccount,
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
              onTap: _showSupportInfo,
            ),
            _SettingsTile(
              icon: Icons.info_outline,
              title: 'Về Intelli Homemaker',
              onTap: _showAboutApp,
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
