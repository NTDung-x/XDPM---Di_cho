import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/recipes_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/widgets/recipe_card.dart';
import 'package:intelli_homemaker_flutter/features/share/presentation/recipe_library_screen.dart';

Widget createRecipeLibraryApp({
  required RecipesController recipesController,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: RecipeLibraryScreen(
      recipesController: recipesController,
    ),
  );
}

void main() {
  testWidgets(
    'recipe discovery is visible without relying on an icon tooltip',
    (tester) async {
      final controller = RecipesController(
        repository: MockSettingsRepository(),
      );
      addTearDown(controller.dispose);
      await controller.load();
      await tester.pumpWidget(
        createRecipeLibraryApp(recipesController: controller),
      );
      await tester.pumpAndSettle();
      expect(find.text('Khám phá công thức'), findsOneWidget);
    },
  );
  group('Recipe flows in RecipeLibrary', () {
    late MockSettingsRepository repository;
    late RecipesController recipesController;

    setUp(() {
      repository = MockSettingsRepository();
      recipesController = RecipesController(repository: repository);
    });

    tearDown(() {
      recipesController.dispose();
    });

    testWidgets('tapping recipe card navigates to recipe detail screen', (
      tester,
    ) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(RecipeCard, 'Lemon Risotto'));
      await tester.pumpAndSettle();

      expect(find.text('Nguyên liệu'), findsOneWidget);
      expect(find.text('Cách làm'), findsOneWidget);
      expect(find.text('Của Minh Châu'), findsOneWidget);
      expect(find.text('Gạo arborio'), findsOneWidget);
    });

    testWidgets('adds recipe via form from RecipeLibrary screen', (
      tester,
    ) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      final addRecipeBtn = find.text('Tạo công thức');
      expect(addRecipeBtn, findsOneWidget);
      await tester.tap(addRecipeBtn);
      await tester.pumpAndSettle();

      expect(find.text('Thêm công thức'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).first,
        'Súp gà ngô non',
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Lưu công thức'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Lưu công thức'));
      await tester.pumpAndSettle();

      expect(find.text('Thêm công thức'), findsNothing);
      expect(find.text('Súp gà ngô non'), findsOneWidget);
    });

    testWidgets('edits recipe from recipe detail screen', (tester) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(RecipeCard, 'Lemon Risotto'));
      await tester.pumpAndSettle();

      // Tap edit button in detail
      final editBtn = find.byTooltip('Chỉnh sửa công thức');
      expect(editBtn, findsOneWidget);
      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      expect(find.text('Sửa công thức'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Lemon Risotto Đặc Biệt',
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Lưu thay đổi'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();

      expect(find.text('Lemon Risotto Đặc Biệt'), findsWidgets);
    });

    testWidgets('deleting recipe from detail confirms and pops back to list', (
      tester,
    ) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(RecipeCard, 'Lemon Risotto'));
      await tester.pumpAndSettle();

      final deleteBtn = find.byTooltip('Xóa công thức');
      expect(deleteBtn, findsOneWidget);
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();

      expect(find.text('Xác nhận xóa?'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Xóa'));
      await tester.pumpAndSettle();

      // Back on RecipeLibrary overview, recipe is gone
      expect(find.text('Chia sẻ & công thức'), findsOneWidget);
      expect(find.text('Lemon Risotto'), findsNothing);
    });

    testWidgets('renders 3 scope tabs and switches scope on tap', (
      tester,
    ) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Của tôi'), findsOneWidget);
      expect(find.text('Gia đình'), findsOneWidget);
      expect(find.text('Đã lưu'), findsOneWidget);
      expect(recipesController.currentScope, RecipeScope.mine);

      await tester.tap(find.text('Gia đình'));
      await tester.pumpAndSettle();

      expect(recipesController.currentScope, RecipeScope.family);
    });

    testWidgets('tapping explore button opens explore recipes screen', (
      tester,
    ) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.explore_outlined),
        ),
        findsNothing,
      );
      final exploreBtn = find.text('Khám phá công thức');
      expect(exploreBtn, findsOneWidget);
      await tester.tap(exploreBtn);
      await tester.pumpAndSettle();

      expect(find.text('Khám phá công thức'), findsOneWidget);
      expect(find.text('Tìm công thức cộng đồng'), findsOneWidget);
    });
  });
}
