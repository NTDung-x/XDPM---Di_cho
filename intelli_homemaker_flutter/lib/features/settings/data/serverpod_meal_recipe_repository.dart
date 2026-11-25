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
    final normalized = draft.normalized();

    // Tìm food items khả dụng cho nguyên liệu
    final foodList = await _client.foodItem.search(limit: 20);
    final defaultFood = foodList.isNotEmpty
        ? foodList.first
        : FoodItem(
            id: UuidValue.fromString('018dc3f0-0000-7000-8000-000000000001'),
            name: 'Nguyên liệu',
          );

    final instances = <FoodItemInstance>[];
    if (normalized.ingredients.isNotEmpty) {
      for (final ing in normalized.ingredients) {
        final match = foodList.where(
          (f) => f.name.toLowerCase() == ing.toLowerCase(),
        );
        instances.add(
          FoodItemInstance(
            foodItem: match.isNotEmpty ? match.first : defaultFood,
            quantity: 1,
          ),
        );
      }
    } else {
      instances.add(FoodItemInstance(foodItem: defaultFood, quantity: 1));
    }

    final steps = normalized.instructions.isNotEmpty
        ? normalized.instructions
              .map((s) => MealRecipeStep(description: s))
              .toList()
        : [MealRecipeStep(description: 'Chế biến món ăn')];

    final created = await _client.mealRecipe.create(
      MealRecipe(
        name: normalized.name,
        mealType: normalized.mealType,
        prepTimeMinutes: normalized.prepTimeMinutes,
        servings: normalized.servings,
        ingredients: instances,
        step: steps,
      ),
    );

    return _mapRecipe(created);
  }

  @override
  Future<Recipe> updateRecipe(Recipe recipe) async {
    final existing = await _client.mealRecipe.getById(
      UuidValue.fromString(recipe.id),
    );
    final updated = await _client.mealRecipe.update(
      existing.copyWith(
        name: recipe.name,
        mealType: recipe.mealType,
        prepTimeMinutes: recipe.prepTimeMinutes,
        servings: recipe.servings,
        step: recipe.instructions.isNotEmpty
            ? recipe.instructions
                  .map((s) => MealRecipeStep(description: s))
                  .toList()
            : existing.step,
      ),
    );
    return _mapRecipe(updated);
  }

  @override
  Future<void> deleteRecipe(String id) async {
    await _client.mealRecipe.delete(UuidValue.fromString(id));
  }

  @override
  Future<List<Recipe>> listMineRecipes({int? limit, int? offset}) async {
    final list = await _client.mealRecipe.listMine(
      limit: limit,
      offset: offset,
    );
    return list.map(_mapRecipe).toList();
  }

  @override
  Future<List<Recipe>> listFamilyRecipes(
    String familyId, {
    int? limit,
    int? offset,
  }) async {
    final list = await _client.mealRecipe.listFamily(
      UuidValue.fromString(familyId),
      limit: limit,
      offset: offset,
    );
    return list.map(_mapRecipe).toList();
  }

  @override
  Future<List<Recipe>> listSavedRecipes({int? limit, int? offset}) async {
    final list = await _client.mealRecipe.listSaved(
      limit: limit,
      offset: offset,
    );
    return list.map(_mapRecipe).toList();
  }

  @override
  Future<List<Recipe>> listPublicRecipes({
    String? search,
    int? limit,
    int? offset,
  }) async {
    final list = await _client.mealRecipe.listPublic(
      search: search,
      limit: limit,
      offset: offset,
    );
    return list.map(_mapRecipe).toList();
  }

  @override
  Future<bool> bookmarkRecipe(String id) async {
    return _client.mealRecipe.saveBookmark(UuidValue.fromString(id));
  }

  @override
  Future<bool> unbookmarkRecipe(String id) async {
    return _client.mealRecipe.removeBookmark(UuidValue.fromString(id));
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

    final resolvedCreator = (r.creatorName?.trim().isNotEmpty ?? false)
        ? r.creatorName!.trim()
        : ((r.creatorId ?? 0) > 0 ? 'Thành viên #${r.creatorId}' : null);

    return Recipe(
      id: id,
      name: r.name.isNotEmpty ? r.name : 'Công thức #$shortId',
      mealType: _localizeMealType(r.mealType),
      prepTimeMinutes: r.prepTimeMinutes,
      servings: r.servings,
      authorName: resolvedCreator,
      ingredients: ingredientsList,
      instructions: stepsList,
      lastUsed: r.createdAt?.toIso8601String().substring(0, 10),
    );
  }

  String _localizeMealType(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'breakfast':
      case 'bữa sáng':
        return 'Bữa sáng';
      case 'lunch':
      case 'bữa trưa':
        return 'Bữa trưa';
      case 'dinner':
      case 'bữa tối':
        return 'Bữa tối';
      case 'snack':
      case 'ăn vặt':
        return 'Ăn vặt';
      default:
        final trimmed = raw?.trim();
        return (trimmed == null || trimmed.isEmpty) ? 'Món ăn' : trimmed;
    }
  }
}
