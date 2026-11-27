import 'package:flutter/material.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'app/app_shell.dart';
import 'app/app_theme.dart';
import 'client.dart';
import 'screens/sign_in_screen.dart';
import 'features/family/data/mock_family_repository.dart';
import 'features/family/data/serverpod_family_repository.dart';
import 'features/fridge/data/mock_food_catalog_repository.dart';
import 'features/fridge/data/mock_fridge_repository.dart';
import 'features/fridge/data/serverpod_food_catalog_repository.dart';
import 'features/fridge/data/serverpod_fridge_repository.dart';
import 'features/home/data/mock_home_repository.dart';
import 'features/home/data/serverpod_home_repository.dart';
import 'features/meal_plan/data/mock_meal_plan_repository.dart';
import 'features/meal_plan/data/serverpod_meal_plan_repository.dart';
import 'features/settings/data/mock_meal_recipe_repository.dart';
import 'features/settings/data/mock_settings_repository.dart';
import 'features/settings/data/serverpod_meal_recipe_repository.dart';
import 'features/settings/data/serverpod_settings_repository.dart';
import 'features/tasks/data/mock_task_repository.dart';
import 'features/tasks/data/serverpod_task_repository.dart';

String? _activeFamilyId;

UuidValue? _activeFamilyGroupIdProvider() {
  final id = _activeFamilyId;
  if (id == null) return null;
  try {
    return UuidValue.fromString(id);
  } catch (_) {
    return null;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initializeClient();
  } catch (_) {
    debugPrint('Serverpod client initialization failed.');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final familyRepo = isClientReady
        ? ServerpodFamilyRepository()
        : MockFamilyRepository();

    final fridgeRepo = isClientReady
        ? ServerpodFridgeRepository(
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockFridgeRepository();

    final taskRepo = isClientReady
        ? ServerpodTaskRepository(
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockTaskRepository();

    final mealPlanRepo = isClientReady
        ? ServerpodMealPlanRepository(
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockMealPlanRepository();

    final catalogRepo = isClientReady
        ? ServerpodFoodCatalogRepository()
        : MockFoodCatalogRepository();

    final mealRecipeRepo = isClientReady
        ? ServerpodMealRecipeRepository(
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockMealRecipeRepository();

    final settingsRepo = isClientReady
        ? ServerpodSettingsRepository(
            mealRecipeRepository: mealRecipeRepo,
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockSettingsRepository();

    final homeRepo = isClientReady
        ? ServerpodHomeRepository(
            taskRepository: taskRepo,
            fridgeRepository: fridgeRepo,
            mealPlanRepository: mealPlanRepo,
            settingsRepository: settingsRepo,
          )
        : MockHomeRepository(
            taskRepository: taskRepo,
            fridgeRepository: fridgeRepo,
            mealPlanRepository: mealPlanRepo,
            settingsRepository: settingsRepo,
          );

    return MaterialApp(
      title: 'Intelli Homemaker',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: SignInScreen(
        child: AppShell(
          fridgeRepository: fridgeRepo,
          mealPlanRepository: mealPlanRepo,
          taskRepository: taskRepo,
          settingsRepository: settingsRepo,
          familyRepository: familyRepo,
          foodCatalogRepository: catalogRepo,
          mealRecipeRepository: mealRecipeRepo,
          homeRepository: homeRepo,
          onActiveFamilyChanged: (id) {
            _activeFamilyId = id;
          },
        ),
      ),
    );
  }
}
