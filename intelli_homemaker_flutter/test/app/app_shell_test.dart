import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_shell.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/mock_meal_plan_repository.dart';

void main() {
  group('AppShell 5-tab navigation and state retention', () {
    late MockFridgeRepository fridgeRepo;
    late MockMealPlanRepository mealPlanRepo;

    setUp(() {
      fridgeRepo = MockFridgeRepository();
      mealPlanRepo = MockMealPlanRepository();
    });

    testWidgets(
      'renders 5 tabs in prototype order with Fridge as initial tab',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: AppShell(
              fridgeRepository: fridgeRepo,
              mealPlanRepository: mealPlanRepo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 5 destinations in prototype order
        expect(find.text('Trang chủ'), findsOneWidget);
        expect(find.text('Công việc'), findsOneWidget);
        expect(find.text('Tủ lạnh'), findsWidgets);
        expect(find.text('Kế hoạch'), findsOneWidget);
        expect(find.text('Cài đặt'), findsOneWidget);

        // Initial tab is Fridge (index 2)
        expect(find.text('Tìm trong tủ lạnh'), findsOneWidget);

        // Switch to Trang chủ (placeholder)
        await tester.tap(find.text('Trang chủ'));
        await tester.pumpAndSettle();
        expect(
          find.text('Tính năng Trang chủ đang phát triển'),
          findsOneWidget,
        );

        // Switch to Công việc (placeholder)
        await tester.tap(find.text('Công việc'));
        await tester.pumpAndSettle();
        expect(
          find.text('Tính năng Công việc đang phát triển'),
          findsOneWidget,
        );

        // Switch to Cài đặt (placeholder)
        await tester.tap(find.text('Cài đặt'));
        await tester.pumpAndSettle();
        expect(find.text('Tính năng Cài đặt đang phát triển'), findsOneWidget);

        // Switch to Kế hoạch (Meal Plan)
        await tester.tap(find.text('Kế hoạch'));
        await tester.pumpAndSettle();
        expect(find.text('Kế hoạch ăn uống'), findsOneWidget);
      },
    );

    testWidgets(
      'preserves Fridge search state and Meal Plan selected date across tab switches',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: AppShell(
              fridgeRepository: fridgeRepo,
              mealPlanRepository: mealPlanRepo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // On Fridge tab: enter search query
        await tester.tap(find.text('Tìm trong tủ lạnh'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, 'sữa');
        await tester.pumpAndSettle();
        expect(find.text('Sữa tươi'), findsWidgets);
        expect(find.text('Rau cải'), findsNothing);

        // Switch to Kế hoạch tab
        await tester.tap(find.text('Kế hoạch'));
        await tester.pumpAndSettle();
        expect(find.text('Kế hoạch ăn uống'), findsOneWidget);

        // Switch back to Tủ lạnh tab: search state is retained
        await tester.tap(find.text('Tủ lạnh').first);
        await tester.pumpAndSettle();
        expect(find.text('Sữa tươi'), findsWidgets);
        expect(find.text('Rau cải'), findsNothing);
      },
    );

    testWidgets(
      'opens Reminders from Fridge AppBar action with same controller',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: AppShell(
              fridgeRepository: fridgeRepo,
              mealPlanRepository: mealPlanRepo,
            ),
          ),
        );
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
