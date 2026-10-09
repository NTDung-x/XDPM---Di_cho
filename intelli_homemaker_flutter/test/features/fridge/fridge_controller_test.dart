import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/fridge_item_draft.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/reminder_preferences.dart';

void main() {
  group('FridgeController & MockFridgeRepository (No 2.5D placement)', () {
    late MockFridgeRepository repository;
    late FridgeController controller;

    setUp(() {
      repository = MockFridgeRepository();
      controller = FridgeController(repository: repository);
    });

    test(
      'loads inventory fixtures and catalog successfully without mode state',
      () async {
        expect(controller.isLoading, isFalse);
        expect(controller.items, isEmpty);

        await controller.load();

        expect(controller.isLoading, isFalse);
        expect(controller.items.isNotEmpty, isTrue);
        expect(controller.catalogFoods.isNotEmpty, isTrue);
      },
    );

    test('updates search query and filters items', () async {
      await controller.load();

      controller.setSearchQuery('sữa');
      expect(controller.searchQuery, 'sữa');
      expect(
        controller.filteredItems.every(
          (item) =>
              item.name.toLowerCase().contains('sữa') ||
              item.note.toLowerCase().contains('sữa'),
        ),
        isTrue,
      );
    });

    test(
      'prevents duplicate food item add and succeeds for new food item without placement fields',
      () async {
        await controller.load();
        final existingFoodId = controller.items.first.foodId;

        final duplicateDraft = FridgeItemDraft(
          foodId: existingFoodId,
          quantity: 1,
          expiryDate: DateTime.now().add(const Duration(days: 3)),
          note: 'Hàng mới mua',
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
        );

        final newResult = await controller.addItem(newDraft);
        expect(newResult, isTrue);
        expect(
          controller.items.any((item) => item.foodId == availableFood.id),
          isTrue,
        );
      },
    );

    test('updates item and saves reminder preferences', () async {
      await controller.load();
      final item = controller.items.first;
      final updatedItem = item.copyWith(
        quantity: 5,
        note: 'Đã cập nhật số lượng',
      );

      await controller.updateItem(updatedItem);
      final found = controller.items.firstWhere((i) => i.id == item.id);
      expect(found.quantity, 5);
      expect(found.note, 'Đã cập nhật số lượng');

      final newPrefs = const ReminderPreferences(
        enabled: true,
        leadTimesInDays: {1, 3},
        reminderHour: 9,
        reminderMinute: 0,
        notificationEnabled: true,
      );
      await controller.savePreferences(newPrefs);
      expect(controller.preferences.enabled, isTrue);
      expect(controller.preferences.reminderHour, 9);
    });
  });
}
