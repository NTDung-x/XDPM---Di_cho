import 'package:flutter/material.dart';
import '../features/fridge/application/fridge_controller.dart';
import '../features/fridge/data/fridge_repository.dart';
import '../features/fridge/presentation/fridge_screen.dart';
import '../features/fridge/presentation/reminders_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.repository});

  final FridgeRepository repository;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final FridgeController _controller;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = FridgeController(repository: widget.repository);
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          FridgeScreen(controller: _controller),
          RemindersScreen(
            controller: _controller,
            onNavigateToFridge: () {
              setState(() {
                _currentIndex = 0;
              });
            },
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
            icon: Icon(Icons.kitchen_outlined),
            selectedIcon: Icon(Icons.kitchen),
            label: 'Tủ lạnh',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Nhắc nhở',
          ),
        ],
      ),
    );
  }
}
