import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/recipes_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/settings_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/settings_screen.dart';

Widget createSettingsApp({
  required SettingsController settingsController,
  required RecipesController recipesController,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: SettingsScreen(
      settingsController: settingsController,
      recipesController: recipesController,
    ),
  );
}

void main() {
  group('Recipe flows in Settings', () {
    late MockSettingsRepository repository;
    late SettingsController settingsController;
    late RecipesController recipesController;

    setUp(() {
      repository = MockSettingsRepository();
      settingsController = SettingsController(repository: repository);
      recipesController = RecipesController(repository: repository);
    });

    tearDown(() {
      settingsController.dispose();
      recipesController.dispose();
    });

    testWidgets('tapping recipe card navigates to recipe detail screen', (
      tester,
    ) async {
      await settingsController.load();
      await recipesController.load();

      await tester.pumpWidget(
        createSettingsApp(
          settingsController: settingsController,
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Lemon Risotto'), 200);
      await tester.tap(find.text('Lemon Risotto'));
      await tester.pumpAndSettle();

      expect(find.text('Ingredients'), findsOneWidget);
      expect(find.text('Instructions'), findsOneWidget);
      expect(find.text('Gạo arborio'), findsOneWidget);
    });

    testWidgets('adds recipe via form from Settings screen', (tester) async {
      await settingsController.load();
      await recipesController.load();

      await tester.pumpWidget(
        createSettingsApp(
          settingsController: settingsController,
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      final addRecipeBtn = find.byTooltip('Thêm công thức');
      await tester.scrollUntilVisible(addRecipeBtn, 200);
      expect(addRecipeBtn, findsOneWidget);
      await tester.tap(addRecipeBtn);
      await tester.pumpAndSettle();

      expect(find.text('Add Recipe'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).first,
        'Súp gà ngô non',
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Save recipe'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Save recipe'));
      await tester.pumpAndSettle();

      expect(find.text('Add Recipe'), findsNothing);
      expect(find.text('Súp gà ngô non'), findsOneWidget);
    });

    testWidgets('edits recipe from recipe detail screen', (tester) async {
      await settingsController.load();
      await recipesController.load();

      await tester.pumpWidget(
        createSettingsApp(
          settingsController: settingsController,
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Lemon Risotto'), 200);
      await tester.tap(find.text('Lemon Risotto'));
      await tester.pumpAndSettle();

      // Tap edit button in detail
      final editBtn = find.byTooltip('Chỉnh sửa công thức');
      expect(editBtn, findsOneWidget);
      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      expect(find.text('Edit Recipe'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Lemon Risotto Đặc Biệt',
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Save changes'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(find.text('Lemon Risotto Đặc Biệt'), findsWidgets);
    });

    testWidgets('deleting recipe from detail confirms and pops back to list', (
      tester,
    ) async {
      await settingsController.load();
      await recipesController.load();

      await tester.pumpWidget(
        createSettingsApp(
          settingsController: settingsController,
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Lemon Risotto'), 200);
      await tester.tap(find.text('Lemon Risotto'));
      await tester.pumpAndSettle();

      final deleteBtn = find.byTooltip('Xóa công thức');
      expect(deleteBtn, findsOneWidget);
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();

      expect(find.text('Delete this item?'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
      await tester.pumpAndSettle();

      // Back on Settings overview, recipe is gone
      expect(find.text('Overview & Family'), findsOneWidget);
      expect(find.text('Lemon Risotto'), findsNothing);
    });
  });
}
