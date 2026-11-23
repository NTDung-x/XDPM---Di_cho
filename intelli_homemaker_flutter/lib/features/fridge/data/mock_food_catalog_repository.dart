import '../domain/food_catalog_item.dart';
import 'food_catalog_repository.dart';

class MockFoodCatalogRepository implements FoodCatalogRepository {
  MockFoodCatalogRepository({List<FoodCatalogItem>? initialItems})
      : _items = List<FoodCatalogItem>.from(initialItems ?? _defaultCatalog);

  static const List<FoodCatalogItem> _defaultCatalog = [
    FoodCatalogItem(
      id: '018dc3f0-0000-7000-8000-000000000101',
      name: 'Sữa tươi',
      categoryName: 'Chưa phân loại',
      tracksQuantity: true,
      iconKey: 'milk',
    ),
    FoodCatalogItem(
      id: '018dc3f0-0000-7000-8000-000000000102',
      name: 'Trứng gà',
      categoryName: 'Chưa phân loại',
      tracksQuantity: true,
      iconKey: 'egg',
    ),
    FoodCatalogItem(
      id: '018dc3f0-0000-7000-8000-000000000103',
      name: 'Cà chua',
      categoryName: 'Chưa phân loại',
      tracksQuantity: true,
      iconKey: 'tomato',
    ),
  ];

  final List<FoodCatalogItem> _items;

  @override
  Future<List<FoodCatalogItem>> searchCatalog({
    String? query,
    int? limit,
    int? offset,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 30));
    final q = query?.trim().toLowerCase() ?? '';
    final filtered = _items.where((i) => q.isEmpty || i.name.toLowerCase().contains(q));
    return List.unmodifiable(filtered.take(limit ?? 50));
  }

  @override
  Future<FoodCatalogItem?> getById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final match = _items.where((i) => i.id == id);
    return match.isNotEmpty ? match.first : null;
  }
}

