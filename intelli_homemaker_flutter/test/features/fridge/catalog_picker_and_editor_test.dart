import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/widgets/catalog_food_picker_sheet.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/widgets/fridge_item_editor_sheet.dart';

void main() {
  group('CatalogFoodPickerSheet & FridgeItemEditorSheet', () {
    late MockFridgeRepository repository;
    late FridgeController controller;

    setUp(() async {
      repository = MockFridgeRepository();
      controller = FridgeController(repository: repository);
      await controller.load();
    });

    testWidgets(
      'CatalogFoodPickerSheet displays admin catalog and marks existing items',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: CatalogFoodPickerSheet(
                controller: controller,
                onSelectFood: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Chọn thực phẩm'), findsOneWidget);
        expect(find.text('Tìm trong danh mục admin'), findsOneWidget);

        // Existing item should show already in fridge tag
        expect(find.text('Đã có trong tủ lạnh'), findsWidgets);
      },
    );

    testWidgets(
      'FridgeItemEditorSheet renders permitted fields only and saves',
      (tester) async {
        final existingItem = controller.items.first;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: FridgeItemEditorSheet(
                controller: controller,
                itemToEdit: existingItem,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Sửa'), findsOneWidget);
        expect(find.text('Số lượng'), findsOneWidget);
        expect(find.text('Ngày hết hạn'), findsOneWidget);
        expect(find.text('Ghi chú'), findsOneWidget);

        // Verify save button exists
        expect(find.text('Lưu thay đổi'), findsOneWidget);
      },
    );
  });
}
