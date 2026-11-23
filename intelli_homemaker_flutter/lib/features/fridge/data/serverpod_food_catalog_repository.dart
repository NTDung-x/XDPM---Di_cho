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
    return items.map(_mapFoodItem).toList();
  }

  @override
  Future<FoodCatalogItem?> getById(String id) async {
    try {
      final item = await _client.foodItem.getById(UuidValue.fromString(id));
      return _mapFoodItem(item);
    } catch (_) {
      return null;
    }
  }

  FoodCatalogItem _mapFoodItem(FoodItem item) {
    return FoodCatalogItem(
      id: item.id!.uuid,
      name: item.name,
      categoryName:
          'Chưa phân loại', // Fallback hiển thị trung tính theo contract
      tracksQuantity: true,
      iconKey: 'food',
    );
  }
}
