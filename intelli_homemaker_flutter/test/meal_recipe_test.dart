import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/recipes_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/meal_recipe_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_meal_recipe_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/serverpod_meal_recipe_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/recipe.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/recipe_draft.dart';

class UnsupportedMealRecipeRepository implements MealRecipeRepository {
  @override
  Future<List<Recipe>> listRecipes({int? limit, int? offset}) async => [];

  @override
  Future<Recipe?> getRecipe(String recipeId) async => null;

  @override
  Future<Recipe> createRecipe(RecipeDraft draft) async {
    throw UnsupportedError(
      'Serverpod chưa lưu trữ đầy đủ metadata công thức (tên, khẩu phần, loại món). '
      'Cần mở rộng MealRecipe schema trước khi kích hoạt tạo từ client.',
    );
  }

  @override
  Future<Recipe> updateRecipe(Recipe recipe) async {
    throw UnsupportedError(
      'Serverpod MealRecipe contract hiện chưa có API cập nhật. '
      'Chỉ có endpoint mealRecipe.list() và mealRecipe.getById().',
    );
  }

  @override
  Future<void> deleteRecipe(String recipeId) async {
    throw UnsupportedError(
      'Serverpod MealRecipe contract hiện chưa có API xóa. '
      'Chỉ có endpoint mealRecipe.list() và mealRecipe.getById().',
    );
  }

  @override
  Future<List<Recipe>> listMineRecipes({int? limit, int? offset}) =>
      listRecipes(limit: limit, offset: offset);

  @override
  Future<List<Recipe>> listFamilyRecipes(
    String familyId, {
    int? limit,
    int? offset,
  }) async => [];

  @override
  Future<List<Recipe>> listSavedRecipes({int? limit, int? offset}) async => [];

  @override
  Future<List<Recipe>> listPublicRecipes({
    String? search,
    int? limit,
    int? offset,
  }) async => [];

  @override
  Future<bool> bookmarkRecipe(String id) async => false;

  @override
  Future<bool> unbookmarkRecipe(String id) async => false;
}

class FailingMealRecipeRepository implements MealRecipeRepository {
  @override
  Future<List<Recipe>> listRecipes({int? limit, int? offset}) async {
    throw Exception('Server recipe list failed');
  }

  @override
  Future<Recipe?> getRecipe(String recipeId) async {
    throw Exception('Server recipe get failed');
  }

  @override
  Future<Recipe> createRecipe(RecipeDraft draft) async {
    throw UnsupportedError('Contract server chưa có API tạo');
  }

  @override
  Future<Recipe> updateRecipe(Recipe recipe) async {
    throw UnsupportedError('Contract server chưa có API cập nhật');
  }

  @override
  Future<void> deleteRecipe(String recipeId) async {
    throw UnsupportedError('Contract server chưa có API xóa');
  }

  @override
  Future<List<Recipe>> listMineRecipes({int? limit, int? offset}) =>
      listRecipes(limit: limit, offset: offset);

  @override
  Future<List<Recipe>> listFamilyRecipes(
    String familyId, {
    int? limit,
    int? offset,
  }) async => [];

  @override
  Future<List<Recipe>> listSavedRecipes({int? limit, int? offset}) async => [];

  @override
  Future<List<Recipe>> listPublicRecipes({
    String? search,
    int? limit,
    int? offset,
  }) async => [];

  @override
  Future<bool> bookmarkRecipe(String id) async => false;

  @override
  Future<bool> unbookmarkRecipe(String id) async => false;
}

void main() {
  group('MockMealRecipeRepository', () {
    late MockMealRecipeRepository repository;

    setUp(() {
      repository = MockMealRecipeRepository();
    });

    test('listRecipes returns sample server-synced recipes', () async {
      final recipes = await repository.listRecipes();
      expect(recipes.length, greaterThanOrEqualTo(2));
      expect(recipes.first.name, isNotEmpty);
      expect(recipes.first.ingredients, isNotEmpty);
      expect(recipes.first.instructions, isNotEmpty);
    });

    test('getRecipe returns matching recipe by id', () async {
      final recipes = await repository.listRecipes();
      final target = recipes.first;

      final fetched = await repository.getRecipe(target.id);
      expect(fetched, isNotNull);
      expect(fetched?.name, target.name);
    });
  });

  group('ServerpodMealRecipeRepository contracts', () {
    test('ServerpodMealRecipeRepository implements MealRecipeRepository', () {
      final repository = ServerpodMealRecipeRepository();
      expect(repository, isA<MealRecipeRepository>());
    });
  });

  group('RecipesController with MealRecipeRepository integration', () {
    late MockSettingsRepository settingsRepo;
    late MockMealRecipeRepository mealRecipeRepo;
    late RecipesController controller;

    setUp(() async {
      settingsRepo = MockSettingsRepository();
      mealRecipeRepo = MockMealRecipeRepository();
      controller = RecipesController(
        repository: settingsRepo,
        mealRecipeRepository: mealRecipeRepo,
      );
      await controller.load();
    });

    tearDown(() {
      controller.dispose();
    });

    test('isUsingServerpod is true when mealRecipeRepository is injected', () {
      expect(controller.isUsingServerpod, isTrue);
    });

    test('load populates recipes from mealRecipeRepository', () async {
      expect(controller.recipes, isNotEmpty);
      expect(controller.errorMessage, isNull);
    });

    test('selectRecipe fetches detail from mealRecipeRepository', () async {
      final target = controller.recipes.first;
      await controller.selectRecipe(target.id);

      expect(controller.selectedRecipe, isNotNull);
      expect(controller.selectedRecipe?.id, target.id);
    });

    test(
      'addRecipe throws UnsupportedError when mealRecipeRepository unsupported',
      () async {
        final unsupportedCtrl = RecipesController(
          repository: settingsRepo,
          mealRecipeRepository: UnsupportedMealRecipeRepository(),
        );
        await unsupportedCtrl.load();

        final draft = RecipeDraft(
          name: 'Phở bò',
          mealType: 'Bữa sáng',
          prepTimeMinutes: 45,
          servings: 2,
          ingredients: ['500g bánh phở'],
          instructions: ['Trần bánh phở'],
        );

        await expectLater(
          unsupportedCtrl.addRecipe(draft),
          throwsA(isA<UnsupportedError>()),
        );

        unsupportedCtrl.dispose();
      },
    );

    test(
      'updateRecipe throws UnsupportedError when mealRecipeRepository unsupported',
      () async {
        final unsupportedCtrl = RecipesController(
          repository: settingsRepo,
          mealRecipeRepository: UnsupportedMealRecipeRepository(),
        );
        await unsupportedCtrl.load();

        const recipe = Recipe(
          id: 'rec-1',
          name: 'Phở',
          mealType: 'Bữa sáng',
          prepTimeMinutes: 30,
          servings: 2,
          ingredients: [],
          instructions: [],
        );

        await expectLater(
          unsupportedCtrl.updateRecipe(recipe),
          throwsA(isA<UnsupportedError>()),
        );

        unsupportedCtrl.dispose();
      },
    );

    test(
      'removeRecipe throws UnsupportedError when mealRecipeRepository unsupported',
      () async {
        final unsupportedCtrl = RecipesController(
          repository: settingsRepo,
          mealRecipeRepository: UnsupportedMealRecipeRepository(),
        );
        await unsupportedCtrl.load();

        await expectLater(
          unsupportedCtrl.removeRecipe('rec-1'),
          throwsA(isA<UnsupportedError>()),
        );

        unsupportedCtrl.dispose();
      },
    );

    test(
      'handles list failure gracefully and populates errorMessage',
      () async {
        final failingCtrl = RecipesController(
          repository: settingsRepo,
          mealRecipeRepository: FailingMealRecipeRepository(),
        );
        await failingCtrl.load();

        expect(
          failingCtrl.errorMessage,
          contains('Không thể tải danh sách công thức'),
        );

        failingCtrl.dispose();
      },
    );
  });
}
