import 'package:flutter/foundation.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';

import '../../../client.dart';
import '../../../shared/utils/app_image_cache.dart';
import '../data/meal_recipe_repository.dart';
import '../data/settings_repository.dart';
import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';

enum RecipeScope { mine, family, saved }

class RecipesController extends ChangeNotifier {
  RecipesController({required this.repository, this.mealRecipeRepository});

  final SettingsRepository repository;
  final MealRecipeRepository? mealRecipeRepository;

  bool _isLoading = false;
  String? _errorMessage;
  List<Recipe> _recipes = [];
  Recipe? _selectedRecipe;
  RecipeScope _currentScope = RecipeScope.mine;
  String? _familyId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Recipe> get recipes => List.unmodifiable(_recipes);
  Recipe? get selectedRecipe => _selectedRecipe;
  bool get isUsingServerpod => mealRecipeRepository != null;
  RecipeScope get currentScope => _currentScope;

  Future<void> setScope(RecipeScope scope, {String? familyId}) async {
    _currentScope = scope;
    if (familyId != null) _familyId = familyId;
    await load();
  }

  Future<void> load({String? familyId}) async {
    if (familyId != null) _familyId = familyId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (mealRecipeRepository != null) {
        switch (_currentScope) {
          case RecipeScope.mine:
            _recipes = await mealRecipeRepository!.listMineRecipes();
            break;
          case RecipeScope.family:
            if (_familyId != null && _familyId!.isNotEmpty) {
              _recipes = await mealRecipeRepository!.listFamilyRecipes(
                _familyId!,
              );
            } else {
              _recipes = [];
            }
            break;
          case RecipeScope.saved:
            _recipes = await mealRecipeRepository!.listSavedRecipes();
            break;
        }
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

      final imageBytes = draft.imageBytes;
      if (imageBytes != null && isClientReady) {
        try {
          final uuid = UuidValue.fromString(created.id);
          final data = ByteData.view(
            imageBytes.buffer,
            imageBytes.offsetInBytes,
            imageBytes.lengthInBytes,
          );
          await client.image.createMealRecipeImage(uuid, data);
          AppImageCache.setMealRecipeImage(created.id, imageBytes);
        } catch (_) {}
      }

      _recipes = [created, ..._recipes];
      notifyListeners();
      return created;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<Recipe> updateRecipe(
    Recipe recipe, {
    Uint8List? imageBytes,
    bool removeImage = false,
  }) async {
    try {
      final Recipe updated;
      if (mealRecipeRepository != null) {
        updated = await mealRecipeRepository!.updateRecipe(recipe);
      } else {
        updated = await repository.updateRecipe(recipe);
      }

      if (isClientReady) {
        try {
          final uuid = UuidValue.fromString(updated.id);
          if (imageBytes != null) {
            final data = ByteData.view(
              imageBytes.buffer,
              imageBytes.offsetInBytes,
              imageBytes.lengthInBytes,
            );
            await client.image.createMealRecipeImage(uuid, data);
            AppImageCache.setMealRecipeImage(updated.id, imageBytes);
          } else if (removeImage) {
            await client.image.deleteMealRecipeImage(uuid);
            AppImageCache.setMealRecipeImage(updated.id, null);
          }
        } catch (_) {}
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

      if (isClientReady) {
        try {
          final uuid = UuidValue.fromString(recipeId);
          await client.image.deleteMealRecipeImage(uuid);
          AppImageCache.setMealRecipeImage(recipeId, null);
        } catch (_) {}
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

  Future<void> toggleBookmark(
    String recipeId, {
    required bool isBookmarked,
  }) async {
    try {
      if (mealRecipeRepository != null) {
        if (isBookmarked) {
          await mealRecipeRepository!.unbookmarkRecipe(recipeId);
        } else {
          await mealRecipeRepository!.bookmarkRecipe(recipeId);
        }
        if (_currentScope == RecipeScope.saved) {
          await load();
        } else {
          notifyListeners();
        }
      }
    } catch (e) {
      _errorMessage = 'Không thể cập nhật đã lưu: $e';
      notifyListeners();
    }
  }
}
