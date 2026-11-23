import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import '../../../client.dart' as app_client;
import '../domain/food_catalog_item.dart';
import 'food_catalog_repository.dart';

class ServerpodFoodCatalogRepository implements FoodCatalogRepository {
  ServerpodFoodCatalogRepository({this.client});

  final Client? client;
  Client get _client => client ?? app_client.client;

  @override
  Future<List<FoodCatalogItem>> searchCatalog({
    String? query,
    int? limit,
    int? offset,
  }) async {
    final cleanQuery = query?.trim();
    final items = await _client.foodItem.search(
      query: cleanQuery == null || cleanQuery.isEmpty ? null : cleanQuery,
      limit: limit ?? 50,
      offset: offset,
    );

    final results = <FoodCatalogItem>[];
    for (final item in items) {
      String categoryName = 'Chưa phân loại';
      if (item.id != null) {
        try {
          final cats = await _client.category.listCategoriesForFoodItem(
            item.id!,
          );
          if (cats.isNotEmpty) {
            categoryName = cats.first.name;
          }
        } catch (_) {}
      }
      results.add(_mapFoodItem(item, categoryName: categoryName));
    }
    return results;
  }

  @override
  Future<FoodCatalogItem?> getById(String id) async {
    try {
      final uuid = UuidValue.fromString(id);
      final item = await _client.foodItem.getById(uuid);
      String categoryName = 'Chưa phân loại';
      try {
        final cats = await _client.category.listCategoriesForFoodItem(uuid);
        if (cats.isNotEmpty) {
          categoryName = cats.first.name;
        }
      } catch (_) {}
      return _mapFoodItem(item, categoryName: categoryName);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<String>> listCategories() async {
    try {
      final cats = await _client.category.search(limit: 100);
      return cats.map((c) => c.name).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<String>> listMeasuringUnits() async {
    try {
      final units = await _client.measuringUnit.list(limit: 100);
      return units.map((u) => u.name).toList();
    } catch (_) {
      return [];
    }
  }

  FoodCatalogItem _mapFoodItem(
    FoodItem item, {
    String categoryName = 'Chưa phân loại',
  }) {
    return FoodCatalogItem(
      id: item.id!.uuid,
      name: item.name,
      categoryName: categoryName,
      tracksQuantity: true,
      iconKey: 'food',
    );
  }
}
