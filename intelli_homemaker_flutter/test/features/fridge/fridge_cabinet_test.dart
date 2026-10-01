import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/widgets/fridge_2_5d_view.dart';

void main() {
  group('FridgeCabinetView', () {
    late MockFridgeRepository repository;
    late FridgeController controller;

    setUp(() async {
      repository = MockFridgeRepository();
      controller = FridgeController(repository: repository);
      await controller.load();
    });

    testWidgets('renders cabinet zones and food sprites', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: FridgeCabinetView(
              controller: controller,
              onOpenEditSheet: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify zone headers exist
      expect(find.text('NGĂN MÁT'), findsOneWidget);
      expect(find.text('NGĂN RAU CỦ'), findsOneWidget);
      expect(find.text('NGĂN ĐÔNG'), findsOneWidget);

      // Verify items exist as sprites
      expect(find.textContaining('Sữa tươi'), findsWidgets);
      expect(find.textContaining('Trứng gà'), findsWidgets);
      expect(find.textContaining('Cà rốt'), findsWidgets);
      expect(find.textContaining('Thịt gà'), findsWidgets);
    });

    testWidgets('quick tap on sprite opens item detail sheet', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: FridgeCabinetView(
              controller: controller,
              onOpenEditSheet: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final milkSprite = find.textContaining('Sữa tươi').first;
      await tester.tap(milkSprite);
      await tester.pumpAndSettle();

      expect(find.text('Chi tiết thực phẩm'), findsOneWidget);
      expect(find.text('Di chuyển tới ngăn…'), findsOneWidget);
    });
  });
}
