import 'package:flutter/material.dart';
import '../features/fridge/application/fridge_controller.dart';
import '../features/fridge/data/food_catalog_repository.dart';
import '../features/fridge/data/fridge_repository.dart';
import '../features/family/application/family_spaces_controller.dart';
import '../features/family/data/family_repository.dart';
import '../features/family/presentation/family_screen.dart';
import '../features/home/application/home_controller.dart';
import '../features/home/data/home_repository.dart';
import '../features/home/data/mock_home_repository.dart';
import '../features/meal_plan/application/meal_plan_controller.dart';
import '../features/meal_plan/data/meal_plan_repository.dart';
import '../features/personal/presentation/personal_screen.dart';
import '../features/share/presentation/recipe_library_screen.dart';
import '../features/settings/application/recipes_controller.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/data/meal_recipe_repository.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/tasks/application/tasks_controller.dart';
import '../features/tasks/data/task_repository.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.fridgeRepository,
    required this.mealPlanRepository,
    required this.taskRepository,
    required this.settingsRepository,
    this.familyRepository,
    this.foodCatalogRepository,
    this.mealRecipeRepository,
    this.homeRepository,
    this.onActiveFamilyChanged,
    this.initialIndex = 0,
  });

  final FridgeRepository fridgeRepository;
  final MealPlanRepository mealPlanRepository;
  final TaskRepository taskRepository;
  final SettingsRepository settingsRepository;
  final FamilyRepository? familyRepository;
  final FoodCatalogRepository? foodCatalogRepository;
  final MealRecipeRepository? mealRecipeRepository;
  final HomeRepository? homeRepository;
  final void Function(String? familyId)? onActiveFamilyChanged;
  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final FridgeController _fridgeController;
  late final MealPlanController _mealPlanController;
  late final TasksController _tasksController;
  late final SettingsController _settingsController;
  late final RecipesController _recipesController;
  late final HomeController _homeController;
  late final FamilySpacesController _familySpacesController;
  late int _currentIndex;
  String? _lastSpaceId;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex >= 0 && widget.initialIndex < 4
        ? widget.initialIndex
        : 0;
    _familySpacesController = FamilySpacesController(
      repository: widget.familyRepository,
    );
    _familySpacesController.addListener(_onFamilySpaceChanged);
    _familySpacesController.load();

    _fridgeController = FridgeController(
      repository: widget.fridgeRepository,
      catalogRepository: widget.foodCatalogRepository,
    );
    _fridgeController.load();

    _mealPlanController = MealPlanController(
      repository: widget.mealPlanRepository,
    );
    _mealPlanController.load();

    _tasksController = TasksController(repository: widget.taskRepository);
    _tasksController.load();

    _settingsController = SettingsController(
      repository: widget.settingsRepository,
    );
    _settingsController.load();

    _recipesController = RecipesController(
      repository: widget.settingsRepository,
      mealRecipeRepository: widget.mealRecipeRepository,
      foodCatalogRepository: widget.foodCatalogRepository,
      activeFamilyIdProvider: widget.familyRepository != null
          ? () => _familySpacesController.selectedSpaceId
          : null,
    );
    _recipesController.load();

    _homeController = HomeController(
      repository:
          widget.homeRepository ??
          MockHomeRepository(
            taskRepository: widget.taskRepository,
            fridgeRepository: widget.fridgeRepository,
            mealPlanRepository: widget.mealPlanRepository,
            settingsRepository: widget.settingsRepository,
          ),
    );
    _homeController.load();
  }

  void _onFamilySpaceChanged() {
    final currentId = _familySpacesController.selectedSpaceId;
    if (currentId != _lastSpaceId) {
      _lastSpaceId = currentId;
      widget.onActiveFamilyChanged?.call(currentId);
      _fridgeController.load();
      _mealPlanController.load();
      _tasksController.load();
      _recipesController.setFamilyId(currentId);
      _recipesController.load();
      _homeController.load();
    }
  }

  @override
  void dispose() {
    _familySpacesController.removeListener(_onFamilySpaceChanged);
    _fridgeController.dispose();
    _mealPlanController.dispose();
    _tasksController.dispose();
    _settingsController.dispose();
    _recipesController.dispose();
    _homeController.dispose();
    _familySpacesController.dispose();
    super.dispose();
  }

  void _onSelectTab(int index) {
    if (index >= 0 && index <= 3) {
      setState(() {
        _currentIndex = index;
      });
      if (index == 0) {
        _homeController.load();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          PersonalScreen(
            homeController: _homeController,
            fridgeController: _fridgeController,
            mealPlanController: _mealPlanController,
            settingsController: _settingsController,
            tasksController: _tasksController,
          ),
          FamilyScreen(
            familySpacesController: _familySpacesController,
            fridgeController: _fridgeController,
            mealPlanController: _mealPlanController,
            tasksController: _tasksController,
            settingsController: _settingsController,
          ),
          RecipeLibraryScreen(recipesController: _recipesController),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onSelectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Cá nhân',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Gia đình',
          ),
          NavigationDestination(
            icon: Icon(Icons.share_outlined),
            selectedIcon: Icon(Icons.share),
            label: 'Chia sẻ',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Cài đặt',
          ),
        ],
      ),
    );
  }
}
