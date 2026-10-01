import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/fridge_screen.dart';

void main() {
  group('FridgeScreen (List mode & Search)', () {
    late MockFridgeRepository repository;
    late FridgeController controller;

    setUp(() async {
      repository = MockFridgeRepository();
      controller = FridgeController(repository: repository);
      await controller.load();
    });

    testWidgets(
      'renders app bar, inventory summary, mode switcher and item list',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: FridgeScreen(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tủ lạnh'), findsOneWidget);
        expect(find.textContaining('loại'), findsOneWidget);
        expect(find.text('Danh sách'), findsOneWidget);
        expect(find.text('Tủ 2.5D'), findsOneWidget);

        expect(find.text('Sữa tươi'), findsWidgets);
        expect(find.text('Trứng gà'), findsWidgets);
        expect(find.text('Rau cải'), findsWidgets);
      },
    );

    testWidgets('search dropbar filters items in list', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: FridgeScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Open search bar
      final searchBar = find.text('Tìm trong tủ lạnh');
      expect(searchBar, findsOneWidget);
      await tester.tap(searchBar);
      await tester.pumpAndSettle();

      // Type query 'sữa'
      await tester.enterText(find.byType(TextField), 'sữa');
      await tester.pumpAndSettle();

      expect(find.text('Sữa tươi'), findsWidgets);
      expect(find.text('Trứng gà'), findsNothing);
    });

    testWidgets('tapping list card opens detail sheet', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: FridgeScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      final milkCard = find.text('Sữa tươi').first;
      await tester.tap(milkCard);
      await tester.pumpAndSettle();

      expect(find.text('Chi tiết thực phẩm'), findsOneWidget);
      expect(find.text('Sửa'), findsOneWidget);
    });
  });
}
