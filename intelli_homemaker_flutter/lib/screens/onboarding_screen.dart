import 'package:flutter/material.dart';

import '../shared/theme/app_colors.dart';
import '../shared/theme/app_tokens.dart';
import '../shared/widgets/app_button.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({
    super.key,
    required this.onLogin,
    required this.onRegister,
  });

  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _BrandMark(),
                  const SizedBox(height: AppSpacing.lg),
                  const _IllustrationPlaceholder(),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Chăm sóc tổ ấm,\ndễ dàng hơn mỗi ngày',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineSmall?.copyWith(
                      fontSize: 28,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Cùng gia đình sắp xếp công việc, bữa ăn và căn bếp trong một nơi.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(label: 'Đăng nhập', onPressed: onLogin),
                  const SizedBox(height: AppSpacing.sm),
                  AppOutlinedButton(
                    label: 'Tạo tài khoản',
                    onPressed: onRegister,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: const Icon(Icons.home_rounded, color: AppColors.primary),
      ),
      const SizedBox(width: AppSpacing.sm),
      Text(
        'Intelli Homemaker',
        style: Theme.of(context).textTheme.titleLarge,
      ),
    ],
  );
}

class _IllustrationPlaceholder extends StatelessWidget {
  const _IllustrationPlaceholder();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Minh họa không gian gia đình',
    image: true,
    child: AspectRatio(
      aspectRatio: 1.24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.sheet),
          border: Border.all(color: AppColors.outline),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 22,
              right: 24,
              child: Icon(
                Icons.auto_awesome_outlined,
                color: AppColors.primaryContainer,
                size: 36,
              ),
            ),
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.family_restroom_rounded,
                color: AppColors.primary,
                size: 64,
              ),
            ),
            Positioned(
              bottom: 18,
              left: 20,
              child: Icon(
                Icons.restaurant_outlined,
                color: AppColors.primaryContainer,
                size: 34,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
