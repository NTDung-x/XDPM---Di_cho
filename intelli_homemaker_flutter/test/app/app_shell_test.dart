import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_shell.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/home/data/mock_home_repository.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/mock_meal_plan_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';

void main() {
  group('AppShell 5-tab navigation and state retention', () {
    late MockFridgeRepository fridgeRepo;
    late MockMealPlanRepository mealPlanRepo;
    late MockTaskRepository taskRepo;
    late MockSettingsRepository settingsRepo;
    late MockHomeRepository homeRepo;

    setUp(() {
      fridgeRepo = MockFridgeRepository();
      mealPlanRepo = MockMealPlanRepository();
      taskRepo = MockTaskRepository();
      settingsRepo = MockSettingsRepository();
      homeRepo = MockHomeRepository(
        taskRepository: taskRepo,
        fridgeRepository: fridgeRepo,
        mealPlanRepository: mealPlanRepo,
        settingsRepository: settingsRepo,
      );
    });

    Widget createShell({int initialIndex = 2}) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        home: AppShell(
          fridgeRepository: fridgeRepo,
          mealPlanRepository: mealPlanRepo,
          taskRepository: taskRepo,
          settingsRepository: settingsRepo,
          homeRepository: homeRepo,
          initialIndex: initialIndex,
        ),
      );
    }

    testWidgets(
      'renders 5 tabs in prototype order with Fridge as initial tab',
      (tester) async {
        await tester.pumpWidget(createShell());
        await tester.pumpAndSettle();

        // 5 destinations in prototype order
        expect(find.text('Trang chủ'), findsOneWidget);
        expect(find.text('Công việc'), findsOneWidget);
        expect(find.text('Tủ lạnh'), findsWidgets);
        expect(find.text('Kế hoạch'), findsOneWidget);
        expect(find.text('Cài đặt'), findsOneWidget);

        // Initial tab is Fridge (index 2)
        expect(find.text('Tìm trong tủ lạnh'), findsOneWidget);

        // Switch to Trang chủ (index 0) - real dashboard
        await tester.tap(find.text('Trang chủ'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Minh Châu'), findsOneWidget);
        expect(find.text('Cần dùng sớm'), findsOneWidget);
        expect(find.text('Bữa ăn hôm nay'), findsOneWidget);

        // Switch to Công việc (index 1) - real tasks screen
        await tester.tap(find.text('Công việc'));
        await tester.pumpAndSettle();
        expect(find.textContaining('TO BUY'), findsOneWidget);
        expect(find.text('Personal'), findsOneWidget);
        expect(find.text('Family Group'), findsOneWidget);

        // Switch to Cài đặt (index 4) - real settings screen
        await tester.tap(find.text('Cài đặt'));
        await tester.pumpAndSettle();
        expect(find.text('Overview & Family'), findsOneWidget);
        expect(find.textContaining('Family Members'), findsOneWidget);
        expect(find.text('Lan Chi'), findsOneWidget);

        // Switch to Kế hoạch (index 3) - Meal Plan screen
        await tester.tap(find.text('Kế hoạch'));
        await tester.pumpAndSettle();
        expect(find.text('Kế hoạch ăn uống'), findsOneWidget);
      },
    );

    testWidgets(
      'navigates from Home stat cards to Tasks (1), Fridge (2), and Plan (3)',
      (tester) async {
        await tester.pumpWidget(createShell(initialIndex: 0));
        await tester.pumpAndSettle();

        // Currently on Home
        expect(find.text('Tasks open'), findsOneWidget);
        expect(find.text('Expiring soon'), findsOneWidget);
        expect(find.text('Meals today'), findsOneWidget);

        // Tap Tasks open -> moves to Tasks (tab 1)
        await tester.tap(find.text('Tasks open'));
        await tester.pumpAndSettle();
        expect(find.textContaining('TO BUY'), findsOneWidget);
        expect(find.text('Personal'), findsOneWidget);

        // Return to Home
        await tester.tap(find.text('Trang chủ'));
        await tester.pumpAndSettle();

        // Tap Expiring soon -> moves to Fridge (tab 2)
        await tester.tap(find.text('Expiring soon'));
        await tester.pumpAndSettle();
        expect(find.text('Tìm trong tủ lạnh'), findsOneWidget);

        // Return to Home
        await tester.tap(find.text('Trang chủ'));
        await tester.pumpAndSettle();

        // Tap Meals today -> moves to Plan (tab 3)
        await tester.tap(find.text('Meals today'));
        await tester.pumpAndSettle();
        expect(find.text('Kế hoạch ăn uống'), findsOneWidget);
      },
    );

    testWidgets(
      'preserves Tasks scope filter and Fridge search state across tab switches',
      (tester) async {
        await tester.pumpWidget(createShell(initialIndex: 1));
        await tester.pumpAndSettle();

        // On Tasks: switch to Family Group
        await tester.tap(find.text('Family Group'));
        await tester.pumpAndSettle();
        expect(find.text('Mua hạt nêm và nước mắm'), findsOneWidget);

        // Switch to Fridge
        await tester.tap(find.text('Tủ lạnh').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tìm trong tủ lạnh'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, 'sữa');
        await tester.pumpAndSettle();
        expect(find.text('Sữa tươi'), findsWidgets);

        // Switch to Settings
        await tester.tap(find.text('Cài đặt'));
        await tester.pumpAndSettle();
        expect(find.text('Overview & Family'), findsOneWidget);

        // Switch back to Tasks: Family Group state retained
        await tester.tap(find.text('Công việc'));
        await tester.pumpAndSettle();
        expect(find.text('Mua hạt nêm và nước mắm'), findsOneWidget);

        // Switch back to Fridge: search state retained
        await tester.tap(find.text('Tủ lạnh').first);
        await tester.pumpAndSettle();
        expect(find.text('Sữa tươi'), findsWidgets);
        expect(find.text('Rau cải'), findsNothing);
      },
    );

    testWidgets(
      'opens Reminders from Fridge AppBar action with same controller',
      (tester) async {
        await tester.pumpWidget(createShell(initialIndex: 2));
        await tester.pumpAndSettle();

        // Tap reminder icon in Fridge AppBar
        final reminderIcon = find.byTooltip('Nhắc nhở');
        expect(reminderIcon, findsOneWidget);
        await tester.tap(reminderIcon);
        await tester.pumpAndSettle();

        // Reminders screen opened
        expect(find.byTooltip('Cài đặt nhắc nhở'), findsOneWidget);
        expect(find.text('Tất cả'), findsOneWidget);

        // Pop back to Fridge
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Back on Fridge
        expect(find.text('Tìm trong tủ lạnh'), findsOneWidget);
      },
    );
  });
}
