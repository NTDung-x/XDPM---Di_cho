import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/fridge_item_draft.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/fridge_view_mode.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/fridge_zone.dart';

void main() {
  group('FridgeController & MockFridgeRepository', () {
    late MockFridgeRepository repository;
    late FridgeController controller;

    setUp(() {
      repository = MockFridgeRepository();
      controller = FridgeController(repository: repository);
    });

    test('loads inventory fixtures and catalog successfully', () async {
      expect(controller.isLoading, isFalse);
      expect(controller.items, isEmpty);

      await controller.load();

      expect(controller.isLoading, isFalse);
      expect(controller.items.isNotEmpty, isTrue);
      expect(controller.catalogFoods.isNotEmpty, isTrue);
      expect(controller.selectedMode, FridgeViewMode.list);
    });

    test('switches mode and updates search query', () async {
      await controller.load();

      controller.setMode(FridgeViewMode.cabinet);
      expect(controller.selectedMode, FridgeViewMode.cabinet);

      controller.setSearchQuery('sữa');
      expect(controller.searchQuery, 'sữa');
    });

    test(
      'prevents duplicate food item add and succeeds for new food item',
      () async {
        await controller.load();
        final existingFoodId = controller.items.first.foodId;

        final duplicateDraft = FridgeItemDraft(
          foodId: existingFoodId,
          quantity: 1,
          expiryDate: DateTime.now().add(const Duration(days: 3)),
          note: 'Hàng mới mua',
          zone: FridgeZone.fresh,
          x: 0.5,
          y: 0.5,
          zIndex: 1,
        );

        final duplicateResult = await controller.addItem(duplicateDraft);
        expect(duplicateResult, isFalse);

        final availableFood = controller.catalogFoods.firstWhere(
          (f) => !controller.items.any((item) => item.foodId == f.id),
        );

        final newDraft = FridgeItemDraft(
          foodId: availableFood.id,
          quantity: 2,
          expiryDate: DateTime.now().add(const Duration(days: 5)),
          note: 'Thực phẩm mới',
          zone: FridgeZone.fresh,
          x: 0.3,
          y: 0.4,
          zIndex: 2,
        );

        final newResult = await controller.addItem(newDraft);
        expect(newResult, isTrue);
        expect(
          controller.items.any((item) => item.foodId == availableFood.id),
          isTrue,
        );
      },
    );

    test('moves item to another zone and position', () async {
      await controller.load();
      final targetItem = controller.items.first;

      controller.moveItem(
        itemId: targetItem.id,
        zone: FridgeZone.freezer,
        x: 0.8,
        y: 0.9,
      );

      final updated = controller.items.firstWhere((i) => i.id == targetItem.id);
      expect(updated.zone, FridgeZone.freezer);
      expect(updated.x, 0.8);
      expect(updated.y, 0.9);
    });
  });
}
