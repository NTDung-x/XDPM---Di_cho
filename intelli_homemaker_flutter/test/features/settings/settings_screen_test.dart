import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/recipes_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/settings_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/family_member.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/family_member_draft.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/profile.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/recipe.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/recipe_draft.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/settings_screen.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/widgets/family_member_form.dart';

class FailingSettingsRepo implements SettingsRepository {
  bool shouldFail = false;
  final MockSettingsRepository delegate = MockSettingsRepository();

  @override
  Future<Profile> getProfile() async {
    if (shouldFail) throw Exception('Profile error');
    return delegate.getProfile();
  }

  @override
  Future<List<FamilyMember>> getFamilyMembers() async {
    if (shouldFail) throw Exception('Family error');
    return delegate.getFamilyMembers();
  }

  @override
  Future<FamilyMember> addFamilyMember(FamilyMemberDraft draft) =>
      delegate.addFamilyMember(draft);

  @override
  Future<FamilyMember> updateFamilyMember(FamilyMember member) =>
      delegate.updateFamilyMember(member);

  @override
  Future<void> removeFamilyMember(String memberId) =>
      delegate.removeFamilyMember(memberId);

  @override
  Future<List<Recipe>> getRecipes() async {
    if (shouldFail) throw Exception('Recipe error');
    return delegate.getRecipes();
  }

  @override
  Future<Recipe> getRecipe(String recipeId) => delegate.getRecipe(recipeId);

  @override
  Future<Recipe> addRecipe(RecipeDraft draft) => delegate.addRecipe(draft);

  @override
  Future<Recipe> updateRecipe(Recipe recipe) => delegate.updateRecipe(recipe);

  @override
  Future<void> removeRecipe(String recipeId) => delegate.removeRecipe(recipeId);
}

Widget createSettingsScreen({
  required SettingsController settingsController,
  required RecipesController recipesController,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(
      body: SettingsScreen(
        settingsController: settingsController,
        recipesController: recipesController,
      ),
    ),
  );
}

void main() {
  group('SettingsScreen Widget Tests', () {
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

    testWidgets('renders profile card and family members overview', (
      tester,
    ) async {
      await settingsController.load();
      await recipesController.load();

      await tester.pumpWidget(
        createSettingsScreen(
          settingsController: settingsController,
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Minh Châu'), findsWidgets);
      expect(find.text('(you)'), findsOneWidget);
      expect(find.text('Lan Chi'), findsOneWidget);
      expect(find.text('Hoàng Nam'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Lemon Risotto'), 200);
      expect(find.text('Lemon Risotto'), findsOneWidget);
    });

    testWidgets('adds family member via modal sheet', (tester) async {
      await settingsController.load();
      await recipesController.load();

      await tester.pumpWidget(
        createSettingsScreen(
          settingsController: settingsController,
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      final addMemberBtn = find.byTooltip('Thêm thành viên');
      expect(addMemberBtn, findsOneWidget);
      await tester.tap(addMemberBtn);
      await tester.pumpAndSettle();

      expect(find.text('Add Family Member'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'bố_hải');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add member'));
      await tester.pumpAndSettle();

      expect(find.text('Add Family Member'), findsNothing);
      expect(find.text('bố_hải'), findsOneWidget);
    });

    testWidgets('updates family member roles', (tester) async {
      await settingsController.load();
      await recipesController.load();

      await tester.pumpWidget(
        createSettingsScreen(
          settingsController: settingsController,
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      // Tap settings on Lan Chi (second member)
      final memberSettingsBtns = find.byTooltip('Cài đặt thành viên');
      await tester.tap(memberSettingsBtns.at(1));
      await tester.pumpAndSettle();

      expect(find.text('Update Member'), findsOneWidget);
      // Change system role to Admin in the member form
      await tester.tap(
        find.descendant(
          of: find.byType(FamilyMemberForm),
          matching: find.text('Admin'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(find.text('Update Member'), findsNothing);
      expect(
        settingsController.familyMembers
            .firstWhere((m) => m.name == 'Lan Chi')
            .systemRole,
        'Admin',
      );
    });

    testWidgets('current user cannot be deleted from member form', (
      tester,
    ) async {
      await settingsController.load();
      await recipesController.load();

      await tester.pumpWidget(
        createSettingsScreen(
          settingsController: settingsController,
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      // Tap settings on Minh Chau (current user, index 0)
      final memberSettingsBtns = find.byTooltip('Cài đặt thành viên');
      await tester.tap(memberSettingsBtns.first);
      await tester.pumpAndSettle();

      expect(find.text('Update Member'), findsOneWidget);
      // Remove member button should NOT be present for current user
      expect(find.text('Remove member'), findsNothing);
    });

    testWidgets(
      'deleting another family member shows confirmation dialog and removes on confirm',
      (tester) async {
        await settingsController.load();
        await recipesController.load();

        await tester.pumpWidget(
          createSettingsScreen(
            settingsController: settingsController,
            recipesController: recipesController,
          ),
        );
        await tester.pumpAndSettle();

        // Tap settings on Lan Chi
        final memberSettingsBtns = find.byTooltip('Cài đặt thành viên');
        await tester.tap(memberSettingsBtns.at(1));
        await tester.pumpAndSettle();

        expect(find.text('Remove member'), findsOneWidget);
        await tester.tap(find.text('Remove member'));
        await tester.pumpAndSettle();

        // Confirmation dialog
        expect(find.text('Delete this item?'), findsOneWidget);
        await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
        await tester.pumpAndSettle();

        expect(find.text('Lan Chi'), findsNothing);
      },
    );

    testWidgets('shows error state with retry on settings load failure', (
      tester,
    ) async {
      final failingRepo = FailingSettingsRepo()..shouldFail = true;
      final errSettingsCtrl = SettingsController(repository: failingRepo);
      final errRecipesCtrl = RecipesController(repository: failingRepo);
      await errSettingsCtrl.load();
      await errRecipesCtrl.load();

      await tester.pumpWidget(
        createSettingsScreen(
          settingsController: errSettingsCtrl,
          recipesController: errRecipesCtrl,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Thử lại'), findsWidgets);

      failingRepo.shouldFail = false;
      await tester.tap(find.text('Thử lại').first);
      await tester.pumpAndSettle();

      expect(find.text('Minh Châu'), findsWidgets);

      errSettingsCtrl.dispose();
      errRecipesCtrl.dispose();
    });
  });
}
