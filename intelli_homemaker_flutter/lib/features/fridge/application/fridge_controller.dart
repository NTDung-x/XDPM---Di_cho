import 'package:flutter/foundation.dart';
import '../data/fridge_repository.dart';
import '../domain/food_catalog_item.dart';
import '../domain/fridge_item.dart';
import '../domain/fridge_item_draft.dart';
import '../domain/reminder_preferences.dart';

class FridgeController extends ChangeNotifier {
  FridgeController({required this.repository});

  final FridgeRepository repository;

  List<FridgeItem> _items = const [];
  List<FoodCatalogItem> _catalogFoods = const [];
  ReminderPreferences _preferences = const ReminderPreferences();
  String _searchQuery = '';
  String? _selectedCategory;
  bool _isLoading = false;
  String? _errorMessage;

  List<FridgeItem> get items => List.unmodifiable(_items);
  List<FoodCatalogItem> get catalogFoods => List.unmodifiable(_catalogFoods);
  ReminderPreferences get preferences => _preferences;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<String> get categories {
    final set = <String>{};
    for (final c in _catalogFoods) {
      if (c.categoryName.trim().isNotEmpty) {
        set.add(c.categoryName.trim());
      }
    }
    return List.unmodifiable(set.toList());
  }

  FoodCatalogItem? getCatalogItem(String foodId) {
    try {
      return _catalogFoods.firstWhere((c) => c.id == foodId);
    } catch (_) {
      return null;
    }
  }

  List<FridgeItem> get filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    final category = _selectedCategory;

    final catalogCategoryMap = {
      for (final c in _catalogFoods) c.id: c.categoryName,
    };

    return _items.where((item) {
      if (category != null) {
        final itemCategory = catalogCategoryMap[item.foodId];
        if (itemCategory != category) {
          return false;
        }
      }
      if (query.isNotEmpty) {
        final matchesName = item.name.toLowerCase().contains(query);
        final matchesNote = item.note.toLowerCase().contains(query);
        if (!matchesName && !matchesNote) {
          return false;
        }
      }
      return true;
    }).toList();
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

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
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

  Future<void> savePreferences(ReminderPreferences value) async {
    _preferences = value;
    await repository.saveReminderPreferences(value);
    notifyListeners();
  }
}
