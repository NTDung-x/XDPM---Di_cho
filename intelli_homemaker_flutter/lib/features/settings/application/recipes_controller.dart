import 'package:flutter/foundation.dart';
import '../data/meal_recipe_repository.dart';
import '../data/settings_repository.dart';
import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';

class RecipesController extends ChangeNotifier {
  RecipesController({
    required this.repository,
    this.mealRecipeRepository,
  });

  final SettingsRepository repository;
  final MealRecipeRepository? mealRecipeRepository;

  bool _isLoading = false;
  String? _errorMessage;
  List<Recipe> _recipes = [];
  Recipe? _selectedRecipe;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Recipe> get recipes => List.unmodifiable(_recipes);
  Recipe? get selectedRecipe => _selectedRecipe;
  bool get isUsingServerpod => mealRecipeRepository != null;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (mealRecipeRepository != null) {
        _recipes = await mealRecipeRepository!.listRecipes();
      } else {
        _recipes = await repository.getRecipes();
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Không thể tải danh sách công thức: $e';
      _recipes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => load();

  Future<void> selectRecipe(String recipeId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (mealRecipeRepository != null) {
        _selectedRecipe = await mealRecipeRepository!.getRecipe(recipeId);
      } else {
        _selectedRecipe = await repository.getRecipe(recipeId);
      }
    } catch (e) {
      _errorMessage = 'Không thể tải chi tiết công thức: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSelectedRecipe() {
    _selectedRecipe = null;
    notifyListeners();
  }

  Future<Recipe> addRecipe(RecipeDraft draft) async {
    draft.validate();
    try {
      final Recipe created;
      if (mealRecipeRepository != null) {
        created = await mealRecipeRepository!.createRecipe(draft);
      } else {
        created = await repository.addRecipe(draft);
      }
      _recipes = [created, ..._recipes];
      notifyListeners();
      return created;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<Recipe> updateRecipe(Recipe recipe) async {
    try {
      final Recipe updated;
      if (mealRecipeRepository != null) {
        updated = await mealRecipeRepository!.updateRecipe(recipe);
      } else {
        updated = await repository.updateRecipe(recipe);
      }
      final index = _recipes.indexWhere((r) => r.id == updated.id);
      if (index != -1) {
        final list = List<Recipe>.from(_recipes);
        list[index] = updated;
        _recipes = list;
      }
      if (_selectedRecipe?.id == updated.id) {
        _selectedRecipe = updated;
      }
      notifyListeners();
      return updated;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeRecipe(String recipeId) async {
    try {
      if (mealRecipeRepository != null) {
        await mealRecipeRepository!.deleteRecipe(recipeId);
      } else {
        await repository.removeRecipe(recipeId);
      }
      _recipes = _recipes.where((r) => r.id != recipeId).toList();
      if (_selectedRecipe?.id == recipeId) {
        _selectedRecipe = null;
      }
      notifyListeners();
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }
}
