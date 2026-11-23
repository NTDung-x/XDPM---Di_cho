import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import '../../../client.dart' as app_client;
import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';
import 'meal_recipe_repository.dart';

class ServerpodMealRecipeRepository implements MealRecipeRepository {
  ServerpodMealRecipeRepository({this.client});

  final Client? client;
  Client get _client => client ?? app_client.client;

  @override
  Future<List<Recipe>> listRecipes({int? limit, int? offset}) async {
    final recipes = await _client.mealRecipe.list(limit: limit, offset: offset);
    return recipes.map(_mapRecipe).toList();
  }

  @override
  Future<Recipe?> getRecipe(String id) async {
    try {
      final r = await _client.mealRecipe.getById(UuidValue.fromString(id));
      return _mapRecipe(r);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Recipe> createRecipe(RecipeDraft draft) async {
    // Contract Serverpod MealRecipe hiện tại chỉ lưu ingredients (FoodItemInstance) và step (MealRecipeStep),
    // chưa có cột lưu name, mealType, prepTimeMinutes, hay servings.
    throw UnsupportedError(
      'Server hiện tại chưa hỗ trợ lưu metadata công thức (tên, khẩu phần, loại món). Cần cập nhật contract server trước khi tạo.',
    );
  }

  @override
  Future<Recipe> updateRecipe(Recipe recipe) async {
    throw UnsupportedError('Server chưa có API cập nhật công thức (update).');
  }

  @override
  Future<void> deleteRecipe(String id) async {
    throw UnsupportedError('Server chưa có API xóa công thức (delete).');
  }

  Recipe _mapRecipe(MealRecipe r) {
    final id = r.id?.uuid ?? '';
    final shortId = id.length > 8 ? id.substring(0, 8) : id;
    final ingredientsList = r.ingredients
        .map(
          (i) =>
              '${i.quantity > 0 ? '${i.quantity} ' : ''}${i.foodItem?.name ?? 'Nguyên liệu'}',
        )
        .toList();
    final stepsList = r.step.map((s) => s.description ?? '').toList();

    return Recipe(
      id: id,
      name: 'Công thức #$shortId',
      mealType: 'Món ăn',
      prepTimeMinutes: null,
      servings: null,
      ingredients: ingredientsList,
      instructions: stepsList,
      lastUsed: r.createdAt?.toIso8601String().substring(0, 10),
    );
  }
}
