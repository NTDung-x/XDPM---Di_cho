import 'package:flutter/foundation.dart';
import '../data/fridge_repository.dart';
import '../domain/food_catalog_item.dart';
import '../domain/fridge_item.dart';
import '../domain/fridge_item_draft.dart';
import '../domain/fridge_view_mode.dart';
import '../domain/fridge_zone.dart';
import '../domain/reminder_preferences.dart';

class FridgeController extends ChangeNotifier {
  FridgeController({required this.repository});

  final FridgeRepository repository;

  List<FridgeItem> _items = const [];
  List<FoodCatalogItem> _catalogFoods = const [];
  ReminderPreferences _preferences = const ReminderPreferences();
  FridgeViewMode _selectedMode = FridgeViewMode.list;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<FridgeItem> get items => List.unmodifiable(_items);
  List<FoodCatalogItem> get catalogFoods => List.unmodifiable(_catalogFoods);
  ReminderPreferences get preferences => _preferences;
  FridgeViewMode get selectedMode => _selectedMode;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<FridgeItem> get filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return items;
    }
    return _items
        .where(
          (item) =>
              item.name.toLowerCase().contains(query) ||
              item.note.toLowerCase().contains(query),
        )
        .toList();
  }

  int get attentionCount {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _items.where((item) {
      if (item.expiryDate == null) return false;
      final exp = DateTime(
        item.expiryDate!.year,
        item.expiryDate!.month,
        item.expiryDate!.day,
      );
      final diffDays = exp.difference(today).inDays;
      return diffDays <= 3; // Expired, today or <= 3 days
    }).length;
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        repository.getFridgeItems(),
        repository.getCatalogFoods(),
        repository.getReminderPreferences(),
      ]);

      _items = results[0] as List<FridgeItem>;
      _catalogFoods = results[1] as List<FoodCatalogItem>;
      _preferences = results[2] as ReminderPreferences;
    } catch (e) {
      _errorMessage = 'Không thể tải dữ liệu tủ lạnh: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setMode(FridgeViewMode mode) {
    if (_selectedMode != mode) {
      _selectedMode = mode;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<bool> addItem(FridgeItemDraft draft) async {
    final success = await repository.addFridgeItem(draft);
    if (success) {
      _items = await repository.getFridgeItems();
      notifyListeners();
    }
    return success;
  }

  Future<void> updateItem(FridgeItem item) async {
    await repository.updateFridgeItem(item);
    _items = await repository.getFridgeItems();
    notifyListeners();
  }

  void moveItem({
    required String itemId,
    required FridgeZone zone,
    required double x,
    required double y,
  }) {
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index != -1) {
      final maxZ = _items.fold<int>(
        0,
        (prev, i) => i.zIndex > prev ? i.zIndex : prev,
      );
      final current = _items[index];
      final updated = current.copyWith(
        zone: zone,
        x: x.clamp(0.05, 0.95),
        y: y.clamp(0.05, 0.95),
        zIndex: maxZ + 1,
      );
      _items = List.of(_items)..[index] = updated;
      repository.updateFridgeItem(updated);
      notifyListeners();
    }
  }

  Future<void> savePreferences(ReminderPreferences value) async {
    _preferences = value;
    await repository.saveReminderPreferences(value);
    notifyListeners();
  }
}
