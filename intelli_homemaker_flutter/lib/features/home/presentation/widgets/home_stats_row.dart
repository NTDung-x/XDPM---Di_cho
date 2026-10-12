import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';

class HomeStatsRow extends StatelessWidget {
  const HomeStatsRow({
    super.key,
    required this.tasksCount,
    required this.expiringCount,
    required this.mealsCount,
    required this.onOpenTasks,
    required this.onOpenFridge,
    required this.onOpenPlan,
  });

  final int tasksCount;
  final int expiringCount;
  final int mealsCount;
  final VoidCallback onOpenTasks;
  final VoidCallback onOpenFridge;
  final VoidCallback onOpenPlan;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildStatCard(
          label: 'Tasks open',
          count: tasksCount,
          icon: Icons.checklist_rtl_outlined,
          onTap: onOpenTasks,
          semanticLabel: '$tasksCount nhiệm vụ đang mở',
        ),
        const SizedBox(width: 10),
        _buildStatCard(
          label: 'Expiring soon',
          count: expiringCount,
          icon: Icons.kitchen_outlined,
          onTap: onOpenFridge,
          semanticLabel: '$expiringCount thực phẩm sắp hết hạn',
        ),
        const SizedBox(width: 10),
        _buildStatCard(
          label: 'Meals today',
          count: mealsCount,
          icon: Icons.calendar_month_outlined,
          onTap: onOpenPlan,
          semanticLabel: '$mealsCount bữa ăn hôm nay',
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required int count,
    required IconData icon,
    required VoidCallback onTap,
    required String semanticLabel,
  }) {
    return Expanded(
      child: Semantics(
        label: semanticLabel,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minHeight: 84),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.outline.withValues(alpha: 0.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(height: 10),
                Text(
                  count.toString(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.0,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
