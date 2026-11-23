import 'package:flutter/material.dart';

import '../../settings/application/recipes_controller.dart';
import '../../settings/domain/recipe.dart';
import '../../settings/presentation/recipe_detail_screen.dart';
import '../../settings/presentation/widgets/recipe_card.dart';
import '../../settings/presentation/widgets/recipe_form.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';

class RecipeLibraryScreen extends StatefulWidget {
  const RecipeLibraryScreen({super.key, required this.recipesController});

  final RecipesController recipesController;

  @override
  State<RecipeLibraryScreen> createState() => _RecipeLibraryScreenState();
}

class _RecipeLibraryScreenState extends State<RecipeLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddRecipe() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => RecipeForm(
        onClose: () => Navigator.pop(sheetContext),
        onSave: (draft) async {
          try {
            await widget.recipesController.addRecipe(draft);
            if (sheetContext.mounted) Navigator.pop(sheetContext);
          } catch (e) {
            final msg = e is UnsupportedError
                ? (e.message ?? 'Server chưa hỗ trợ tạo công thức.')
                : 'Không thể tạo công thức: $e';
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(msg)),
              );
            }
          }
        },
      ),
    );
  }

  void _openRecipe(Recipe recipe) {
    widget.recipesController.selectRecipe(recipe.id);
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(
          recipe: recipe,
          recipesController: widget.recipesController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.recipesController,
      builder: (context, _) {
        final recipes = widget.recipesController.recipes.where((recipe) {
          final query = _query.trim().toLowerCase();
          return query.isEmpty ||
              recipe.name.toLowerCase().contains(query) ||
              recipe.mealType.toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Share & công thức')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddRecipe,
            icon: const Icon(Icons.add),
            label: const Text('Tạo công thức'),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: AppSpacing.page.copyWith(top: AppSpacing.sm),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      labelText: 'Tìm công thức',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Xóa tìm kiếm',
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ),
                Expanded(
                  child: _buildContent(recipes),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(List<Recipe> recipes) {
    final controller = widget.recipesController;
    if (controller.isLoading && controller.recipes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.errorMessage != null && controller.recipes.isEmpty) {
      return _LibraryMessage(
        icon: Icons.error_outline,
        message: controller.errorMessage!,
        actionLabel: 'Thử lại',
        onAction: controller.retry,
      );
    }
    if (recipes.isEmpty) {
      return _LibraryMessage(
        icon: Icons.restaurant_menu_outlined,
        message: _query.isEmpty
            ? 'Chưa có công thức nào.'
            : 'Không tìm thấy công thức phù hợp.',
        actionLabel: _query.isEmpty ? 'Tạo công thức' : null,
        onAction: _query.isEmpty ? _openAddRecipe : null,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 900
            ? 4
            : width >= 600
            ? 3
            : 2;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            96,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            childAspectRatio: width < 380 ? 0.7 : 0.78,
          ),
          itemCount: recipes.length,
          itemBuilder: (context, index) => RecipeCard(
            recipe: recipes[index],
            onTap: () => _openRecipe(recipes[index]),
          ),
        );
      },
    );
  }
}

class _LibraryMessage extends StatelessWidget {
  const _LibraryMessage({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: AppColors.textSecondary),
          const SizedBox(height: AppSpacing.md),
          Text(message, textAlign: TextAlign.center),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    ),
  );
}
