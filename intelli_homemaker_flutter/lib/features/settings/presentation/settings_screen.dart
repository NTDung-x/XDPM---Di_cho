import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../screens/component/share_delete_dialog.dart';
import '../application/recipes_controller.dart';
import '../application/settings_controller.dart';
import '../domain/family_member.dart';
import '../domain/recipe.dart';
import 'recipe_detail_screen.dart';
import 'widgets/family_member_form.dart';
import 'widgets/family_member_list.dart';
import 'widgets/profile_card.dart';
import 'widgets/recipe_card.dart';
import 'widgets/recipe_form.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settingsController,
    required this.recipesController,
  });

  final SettingsController settingsController;
  final RecipesController recipesController;

  void _openAddMember(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => FamilyMemberForm(
        onClose: () => Navigator.pop(bottomSheetContext),
        onSave: (draft) async {
          await settingsController.addMember(draft);
          if (bottomSheetContext.mounted) {
            Navigator.pop(bottomSheetContext);
          }
        },
      ),
    );
  }

  void _openMemberSettings(BuildContext context, FamilyMember member) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => FamilyMemberForm(
        initialMember: member,
        onClose: () => Navigator.pop(bottomSheetContext),
        onSave: (draft) async {
          final updated = member.copyWith(
            familyRole: draft.familyRole,
            systemRole: draft.systemRole,
          );
          await settingsController.updateMember(updated);
          if (bottomSheetContext.mounted) {
            Navigator.pop(bottomSheetContext);
          }
        },
        onDelete: member.isCurrentUser
            ? null
            : () {
                Navigator.pop(bottomSheetContext);
                _confirmDeleteMember(context, member);
              },
      ),
    );
  }

  void _confirmDeleteMember(BuildContext context, FamilyMember member) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => DeleteConfirmDialog(
        itemName: member.name,
        message:
            'Bạn có chắc chắn muốn xóa "${member.name}" khỏi gia đình không?',
        onCancel: () => Navigator.pop(dialogContext),
        onConfirm: () async {
          Navigator.pop(dialogContext);
          try {
            await settingsController.removeMember(member.id);
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Không thể xóa thành viên: $e')),
              );
            }
          }
        },
      ),
    );
  }

  void _openAddRecipe(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => RecipeForm(
        onClose: () => Navigator.pop(bottomSheetContext),
        onSave: (draft) async {
          await recipesController.addRecipe(draft);
          if (bottomSheetContext.mounted) {
            Navigator.pop(bottomSheetContext);
          }
        },
      ),
    );
  }

  void _openRecipeDetail(BuildContext context, Recipe recipe) {
    recipesController.selectRecipe(recipe.id);
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (ctx) => RecipeDetailScreen(
          recipe: recipe,
          recipesController: recipesController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([settingsController, recipesController]),
      builder: (context, _) {
        final isSettingsLoading =
            settingsController.isLoading && settingsController.profile == null;
        final hasSettingsError =
            settingsController.errorMessage != null &&
            settingsController.profile == null;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Overview & Family',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ),
          body: SafeArea(
            child: hasSettingsError
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: AppColors.danger,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            settingsController.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              settingsController.retry();
                              recipesController.retry();
                            },
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    ),
                  )
                : isSettingsLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () async {
                      await Future.wait([
                        settingsController.retry(),
                        recipesController.retry(),
                      ]);
                    },
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      children: [
                        if (settingsController.profile != null)
                          ProfileCard(profile: settingsController.profile!),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Family Members · ${settingsController.familyMembers.length}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            IconButton(
                              onPressed: () => _openAddMember(context),
                              tooltip: 'Thêm thành viên',
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: AppColors.primary,
                              ),
                              style: IconButton.styleFrom(
                                minimumSize: const Size(48, 48),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        FamilyMemberList(
                          members: settingsController.familyMembers,
                          onSettingsTap: (member) =>
                              _openMemberSettings(context, member),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Recipes · ${recipesController.recipes.length}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            IconButton(
                              onPressed: () => _openAddRecipe(context),
                              tooltip: 'Thêm công thức',
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: AppColors.primary,
                              ),
                              style: IconButton.styleFrom(
                                minimumSize: const Size(48, 48),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (recipesController.recipes.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Text(
                                'Chưa có công thức nào. Chạm + để thêm mới.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.82,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                            itemCount: recipesController.recipes.length,
                            itemBuilder: (context, index) {
                              final recipe = recipesController.recipes[index];
                              return RecipeCard(
                                recipe: recipe,
                                onTap: () => _openRecipeDetail(context, recipe),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}
