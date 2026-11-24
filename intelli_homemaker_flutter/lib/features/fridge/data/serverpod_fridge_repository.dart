import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../../client.dart' as app_client;
import '../domain/food_catalog_item.dart';
import '../domain/fridge_item.dart';
import '../domain/fridge_item_draft.dart';
import '../domain/reminder_preferences.dart';
import 'fridge_repository.dart';

/// Repository quản lý thực phẩm trong tủ lạnh kết nối Serverpod Endpoint ([FridgeItemEndpoint]).
class ServerpodFridgeRepository implements FridgeRepository {
  ServerpodFridgeRepository({
    this.client,
    this.activeFamilyGroupIdProvider,
  });

  final protocol.Client? client;
  final protocol.UuidValue? Function()? activeFamilyGroupIdProvider;

  protocol.Client get _client => client ?? app_client.client;

  ReminderPreferences _preferences = const ReminderPreferences();
  List<protocol.MeasuringUnit>? _cachedUnits;

  @override
  Future<List<FoodCatalogItem>> getCatalogFoods() async {
    try {
      final items = await _client.foodItem.search(limit: 50);
      return items.map((f) {
        return FoodCatalogItem(
          id: f.id!.uuid,
          name: f.name,
          categoryName: 'Thực phẩm',
          unitName: 'phần',
          tracksQuantity: true,
          iconKey: _guessIconKey(f.name),
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<FridgeItem>> getFridgeItems() async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) return const [];

    try {
      final items = await _client.fridgeItem.listByFamily(familyId);
      return items.map(_mapFridgeItem).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<bool> addFridgeItem(FridgeItemDraft draft) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) {
      throw StateError('Chưa chọn nhóm gia đình.');
    }

    final foodId = protocol.UuidValue.fromString(draft.foodId);
    final unitId = await _resolveMeasuringUnitId();

    final item = protocol.FridgeItem(
      familyId: familyId,
      foodItemId: foodId,
      quantity: draft.quantity ?? 1.0,
      measuringUnitId: unitId,
      expiry: draft.expiryDate,
    );

    await _client.fridgeItem.create(item);
    return true;
  }

  @override
  Future<void> updateFridgeItem(FridgeItem item) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) {
      throw StateError('Chưa chọn nhóm gia đình.');
    }

    final unitId = await _resolveMeasuringUnitId();

    final updated = protocol.FridgeItem(
      id: protocol.UuidValue.fromString(item.id),
      familyId: familyId,
      foodItemId: protocol.UuidValue.fromString(item.foodId),
      quantity: item.quantity ?? 1.0,
      measuringUnitId: unitId,
      expiry: item.expiryDate,
    );

    await _client.fridgeItem.update(updated);
  }

  Future<void> deleteFridgeItem(String itemId) async {
    await _client.fridgeItem.delete(protocol.UuidValue.fromString(itemId));
  }

  @override
  Future<ReminderPreferences> getReminderPreferences() async {
    return _preferences;
  }

  @override
  Future<void> saveReminderPreferences(ReminderPreferences preferences) async {
    _preferences = preferences;
  }

  FridgeItem _mapFridgeItem(protocol.FridgeItem item) {
    final foodName = item.foodItem?.name ?? 'Thực phẩm';
    return FridgeItem(
      id: item.id!.uuid,
      foodId: item.foodItemId.uuid,
      name: foodName,
      iconKey: _guessIconKey(foodName),
      unitName: item.measuringUnit?.name ?? 'phần',
      quantity: item.quantity,
      expiryDate: item.expiry,
      note: '',
    );
  }

  Future<protocol.UuidValue> _resolveMeasuringUnitId() async {
    if (_cachedUnits == null || _cachedUnits!.isEmpty) {
      try {
        _cachedUnits = await _client.measuringUnit.list(limit: 10);
      } catch (_) {
        _cachedUnits = const [];
      }
    }
    if (_cachedUnits != null && _cachedUnits!.isNotEmpty) {
      return _cachedUnits!.first.id!;
    }
    return protocol.UuidValue.fromString('018e0000-0000-7000-8000-000000000001');
  }

  static String _guessIconKey(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('sữa')) return 'milk';
    if (lower.contains('trứng')) return 'egg';
    if (lower.contains('cà chua')) return 'tomato';
    if (lower.contains('rau') || lower.contains('cải')) return 'cabbage';
    if (lower.contains('cà rốt')) return 'carrot';
    if (lower.contains('gà') || lower.contains('thịt')) return 'chicken';
    if (lower.contains('đá')) return 'ice';
    return 'fridge_item';
  }
}
