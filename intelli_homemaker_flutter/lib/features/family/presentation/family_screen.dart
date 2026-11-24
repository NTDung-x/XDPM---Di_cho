import 'package:flutter/material.dart';

import '../../fridge/application/fridge_controller.dart';
import '../../fridge/presentation/fridge_screen.dart';
import '../../fridge/presentation/reminders_screen.dart';
import '../../meal_plan/application/meal_plan_controller.dart';
import '../../meal_plan/presentation/meal_plan_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../../tasks/application/tasks_controller.dart';
import '../../tasks/domain/task_item.dart';
import '../../tasks/presentation/tasks_screen.dart';
import '../application/family_spaces_controller.dart';
import 'widgets/family_space_form_sheet.dart';
import 'widgets/family_space_picker_sheet.dart';
import 'family_members_screen.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';

class FamilyScreen extends StatelessWidget {
  const FamilyScreen({
    super.key,
    required this.familySpacesController,
    required this.fridgeController,
    required this.mealPlanController,
    required this.tasksController,
    required this.settingsController,
  });

  final FamilySpacesController familySpacesController;
  final FridgeController fridgeController;
  final MealPlanController mealPlanController;
  final TasksController tasksController;
  final SettingsController settingsController;

  void _openFamilyPicker(BuildContext context) {
    final familyScreenContext = context;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => FamilySpacePickerSheet(
        spaces: familySpacesController.spaces,
        selectedSpace: familySpacesController.selectedSpace,
        onSelect: (id) {
          familySpacesController.select(id);
          Navigator.pop(sheetContext);
        },
        onCreate: () {
          Navigator.pop(sheetContext);
          _openCreateFamily(familyScreenContext);
        },
      ),
    );
  }

  void _openCreateFamily(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => FamilySpaceFormSheet(
        onCreate: (name) async {
          try {
            await familySpacesController.createSpace(name);
            if (sheetContext.mounted) {
              Navigator.pop(sheetContext);
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Không thể tạo gia đình: $e')),
              );
            }
          }
        },
      ),
    );
  }

  void _openPage(BuildContext context, Widget page) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  void _openReminders(BuildContext context) {
    _openPage(
      context,
      RemindersScreen(
        controller: fridgeController,
        onNavigateToFridge: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _openFamilyTasks(BuildContext context) async {
    await tasksController.setScope(TaskScope.family);
    if (!context.mounted) return;
    _openPage(context, TasksScreen(controller: tasksController));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([familySpacesController, settingsController]),
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.md,
        title: Semantics(
          button: true,
          label: familySpacesController.selectedSpace != null
              ? 'Đang chọn ${familySpacesController.selectedSpace!.name}. Chạm để đổi gia đình.'
              : 'Chưa chọn gia đình. Chạm để chọn hoặc tạo gia đình.',
          child: OutlinedButton.icon(
            onPressed: () => _openFamilyPicker(context),
            icon: const Icon(Icons.groups_outlined),
            label: Text(
              familySpacesController.selectedSpace?.name ??
                  'Chưa chọn gia đình',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            iconAlignment: IconAlignment.start,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              side: const BorderSide(color: AppColors.outline),
              foregroundColor: AppColors.textPrimary,
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Nhắc nhở thực phẩm',
            onPressed: () => _openReminders(context),
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          // Highlighted Family Selector Card
          Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            color: AppColors.primaryContainer.withValues(alpha: 0.35),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              side: BorderSide(
                color: AppColors.primary.withValues(alpha: 0.25),
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              onTap: () => _openFamilyPicker(context),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      child: Icon(Icons.groups_rounded, size: 28),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            familySpacesController.selectedSpace?.name ??
                                'Chưa chọn gia đình',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Không gian sinh hoạt dùng chung',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openFamilyPicker(context),
                      icon: const Icon(Icons.swap_horiz, size: 18),
                      label: const Text('Đổi'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(60, 36),
                        maximumSize: const Size(120, 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Không gian gia đình',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Các công cụ quản lý và sinh hoạt dùng chung trong gia đình.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // 2x2 Feature Grid
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _FamilyFeatureGridCard(
                icon: Icons.people_outline,
                title: 'Thành viên',
                subtitle: familySpacesController.selectedSpace != null
                    ? '${familySpacesController.members.length} thành viên'
                    : '${settingsController.familyMembers.length} thành viên',
                onTap: () => _openPage(
                  context,
                  FamilyMembersScreen(
                    settingsController: settingsController,
                    familySpacesController: familySpacesController,
                  ),
                ),
              ),
              _FamilyFeatureGridCard(
                icon: Icons.kitchen_outlined,
                title: 'Tủ lạnh chung',
                subtitle: 'Thực phẩm & hạn dùng',
                onTap: () => _openPage(
                  context,
                  FridgeScreen(
                    controller: fridgeController,
                    onOpenReminders: () => _openReminders(context),
                  ),
                ),
              ),
              _FamilyFeatureGridCard(
                icon: Icons.checklist_outlined,
                title: 'Công việc',
                subtitle: 'Việc cần làm chung',
                onTap: () => _openFamilyTasks(context),
              ),
              _FamilyFeatureGridCard(
                icon: Icons.restaurant_menu_outlined,
                title: 'Bữa ăn',
                subtitle: 'Lịch ăn uống gia đình',
                onTap: () => _openPage(
                  context,
                  MealPlanScreen(controller: mealPlanController),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _FamilyFeatureGridCard extends StatelessWidget {
  const _FamilyFeatureGridCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      side: const BorderSide(color: AppColors.outline),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primaryContainer,
              foregroundColor: AppColors.primary,
              child: Icon(icon, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
