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
          Navigator.pop(sheetContext);
          try {
            await familySpacesController.createSpace(name);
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
            label: Flexible(
              child: Text(
                familySpacesController.selectedSpace?.name ?? 'Chưa chọn gia đình',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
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
          Text(
            'Không gian gia đình',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Chọn gia đình để xem các công cụ dùng chung.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _FamilyFeatureTile(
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
          _FamilyFeatureTile(
            icon: Icons.kitchen_outlined,
            title: 'Tủ lạnh chung',
            subtitle: 'Thực phẩm và hạn sử dụng',
            onTap: () => _openPage(
              context,
              FridgeScreen(
                controller: fridgeController,
                onOpenReminders: () => _openReminders(context),
              ),
            ),
          ),
          _FamilyFeatureTile(
            icon: Icons.checklist_outlined,
            title: 'Công việc',
            subtitle: 'Danh sách việc cần làm',
            onTap: () => _openFamilyTasks(context),
          ),
          _FamilyFeatureTile(
            icon: Icons.restaurant_menu_outlined,
            title: 'Bữa ăn',
            subtitle: 'Kế hoạch và lịch bữa ăn',
            onTap: () => _openPage(
              context,
              MealPlanScreen(controller: mealPlanController),
            ),
          ),
        ],
      ),
    ),
  );
}

class _FamilyFeatureTile extends StatelessWidget {
  const _FamilyFeatureTile({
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
    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: ListTile(
      minTileHeight: 72,
      leading: CircleAvatar(
        backgroundColor: AppColors.primaryContainer,
        foregroundColor: AppColors.primary,
        child: Icon(icon),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}
