import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';

abstract interface class MealRecipeRepository {
  Future<List<Recipe>> listRecipes({int? limit, int? offset});
  Future<Recipe?> getRecipe(String id);
  Future<Recipe> createRecipe(RecipeDraft draft);
  Future<Recipe> updateRecipe(Recipe recipe);
  Future<void> deleteRecipe(String id);
}
