import 'package:flutter/material.dart';
import 'app/app_shell.dart';
import 'app/app_theme.dart';
import 'client.dart';
import 'screens/sign_in_screen.dart';
import 'features/family/data/mock_family_repository.dart';
import 'features/family/data/serverpod_family_repository.dart';
import 'features/fridge/data/mock_food_catalog_repository.dart';
import 'features/fridge/data/mock_fridge_repository.dart';
import 'features/fridge/data/serverpod_food_catalog_repository.dart';
import 'features/meal_plan/data/mock_meal_plan_repository.dart';
import 'features/settings/data/mock_meal_recipe_repository.dart';
import 'features/settings/data/mock_settings_repository.dart';
import 'features/settings/data/serverpod_meal_recipe_repository.dart';
import 'features/tasks/data/mock_task_repository.dart';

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
    return MaterialApp(
      title: 'Intelli Homemaker',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: SignInScreen(
        child: AppShell(
          fridgeRepository: MockFridgeRepository(),
          mealPlanRepository: MockMealPlanRepository(),
          taskRepository: MockTaskRepository(),
          settingsRepository: MockSettingsRepository(),
          familyRepository: isClientReady
              ? ServerpodFamilyRepository()
              : MockFamilyRepository(),
          foodCatalogRepository: isClientReady
              ? ServerpodFoodCatalogRepository()
              : MockFoodCatalogRepository(),
          mealRecipeRepository: isClientReady
              ? ServerpodMealRecipeRepository()
              : MockMealRecipeRepository(),
        ),
      ),
    );
  }
}
