import 'package:flutter/material.dart';
import '../features/fridge/application/fridge_controller.dart';
import '../features/fridge/data/fridge_repository.dart';
import '../features/fridge/presentation/fridge_screen.dart';
import '../features/fridge/presentation/reminders_screen.dart';
import '../features/home/application/home_controller.dart';
import '../features/home/data/home_repository.dart';
import '../features/home/data/mock_home_repository.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/meal_plan/application/meal_plan_controller.dart';
import '../features/meal_plan/data/meal_plan_repository.dart';
import '../features/meal_plan/presentation/meal_plan_screen.dart';
import '../features/settings/application/recipes_controller.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/tasks/application/tasks_controller.dart';
import '../features/tasks/data/task_repository.dart';
import '../features/tasks/presentation/tasks_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.fridgeRepository,
    required this.mealPlanRepository,
    required this.taskRepository,
    required this.settingsRepository,
    this.homeRepository,
    this.initialIndex = 2,
  });

  final FridgeRepository fridgeRepository;
  final MealPlanRepository mealPlanRepository;
  final TaskRepository taskRepository;
  final SettingsRepository settingsRepository;
  final HomeRepository? homeRepository;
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
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    _fridgeController = FridgeController(repository: widget.fridgeRepository);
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

  @override
  void dispose() {
    _fridgeController.dispose();
    _mealPlanController.dispose();
    _tasksController.dispose();
    _settingsController.dispose();
    _recipesController.dispose();
    _homeController.dispose();
    super.dispose();
  }

  void _openReminders() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => RemindersScreen(
          controller: _fridgeController,
          onNavigateToFridge: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  void _onSelectTab(int index) {
    if (index >= 0 && index <= 4) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            controller: _homeController,
            onOpenTasks: () => _onSelectTab(1),
            onOpenFridge: () => _onSelectTab(2),
            onOpenPlan: () => _onSelectTab(3),
          ),
          TasksScreen(
            controller: _tasksController,
          ),
          FridgeScreen(
            controller: _fridgeController,
            onOpenReminders: _openReminders,
          ),
          MealPlanScreen(
            controller: _mealPlanController,
          ),
          SettingsScreen(
            settingsController: _settingsController,
            recipesController: _recipesController,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onSelectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_box_outlined),
            selectedIcon: Icon(Icons.check_box),
            label: 'Công việc',
          ),
          NavigationDestination(
            icon: Icon(Icons.kitchen_outlined),
            selectedIcon: Icon(Icons.kitchen),
            label: 'Tủ lạnh',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Kế hoạch',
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
