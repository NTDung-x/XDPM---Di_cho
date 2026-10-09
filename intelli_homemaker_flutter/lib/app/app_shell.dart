import 'package:flutter/material.dart';
import '../app/app_theme.dart';
import '../features/fridge/application/fridge_controller.dart';
import '../features/fridge/data/fridge_repository.dart';
import '../features/fridge/presentation/fridge_screen.dart';
import '../features/fridge/presentation/reminders_screen.dart';
import '../features/meal_plan/application/meal_plan_controller.dart';
import '../features/meal_plan/data/meal_plan_repository.dart';
import '../features/meal_plan/presentation/meal_plan_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.fridgeRepository,
    required this.mealPlanRepository,
    this.initialIndex = 2,
  });

  final FridgeRepository fridgeRepository;
  final MealPlanRepository mealPlanRepository;
  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final FridgeController _fridgeController;
  late final MealPlanController _mealPlanController;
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
  }

  @override
  void dispose() {
    _fridgeController.dispose();
    _mealPlanController.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const _PlaceholderTab(
            title: 'Trang chủ',
            icon: Icons.home_outlined,
          ),
          const _PlaceholderTab(
            title: 'Công việc',
            icon: Icons.check_box_outlined,
          ),
          FridgeScreen(
            controller: _fridgeController,
            onOpenReminders: _openReminders,
          ),
          MealPlanScreen(
            controller: _mealPlanController,
          ),
          const _PlaceholderTab(
            title: 'Cài đặt',
            icon: Icons.settings_outlined,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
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

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              'Tính năng $title đang phát triển',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
