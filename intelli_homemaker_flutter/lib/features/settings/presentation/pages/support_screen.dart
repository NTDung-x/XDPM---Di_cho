import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chăm sóc khách hàng'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            'Kênh hỗ trợ trực tiếp',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Đội ngũ hỗ trợ của Intelli Homemaker luôn sẵn sàng trợ giúp bạn trong quá trình sử dụng.',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(
                    Icons.phone_in_talk_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    '1900 6868',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Tổng đài hỗ trợ (8:00 - 18:00 hàng ngày)'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 14),
                ),
                Divider(height: 1, indent: 56),
                ListTile(
                  leading: Icon(
                    Icons.email_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    'support@intellihomemaker.app',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Phản hồi trong vòng 24 giờ làm việc'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 14),
                ),
                Divider(height: 1, indent: 56),
                ListTile(
                  leading: Icon(
                    Icons.language_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    'https://intellihomemaker.app',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Trung tâm trợ giúp trực tuyến và hướng dẫn'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Câu hỏi thường gặp',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Card(
            child: ExpansionTile(
              leading: Icon(Icons.help_outline, color: AppColors.primary),
              title: Text('Làm thế nào để mời thành viên vào gia đình?'),
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    'Bạn vào mục "Gia đình" ở thanh điều hướng dưới, chọn "Thành viên", sau đó bấm "Thêm thành viên" và nhập địa chỉ email của người thân.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Card(
            child: ExpansionTile(
              leading: Icon(Icons.help_outline, color: AppColors.primary),
              title: Text('Cách thiết lập cảnh báo thực phẩm hết hạn?'),
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    'Khi thêm thực phẩm vào tủ lạnh, bạn chỉ cần chọn ngày hết hạn. Hệ thống sẽ tự động lập lịch thông báo nhắc nhở các thành viên trong gia đình trước khi đồ ăn hết hạn.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
