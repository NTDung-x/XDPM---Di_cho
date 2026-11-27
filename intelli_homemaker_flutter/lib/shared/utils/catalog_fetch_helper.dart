import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

/// Tải toàn bộ danh sách [protocol.FoodItem] từ server theo từng trang [pageSize].
Future<List<protocol.FoodItem>> fetchAllFoodItems(
  protocol.Client client, {
  String? query,
  int pageSize = 100,
}) async {
  final cleanQuery = query?.trim();
  final effectiveQuery = cleanQuery == null || cleanQuery.isEmpty
      ? null
      : cleanQuery;
  final items = <protocol.FoodItem>[];
  var offset = 0;

  while (true) {
    final batch = await client.foodItem.search(
      query: effectiveQuery,
      limit: pageSize,
      offset: offset,
    );
    items.addAll(batch);
    if (batch.length < pageSize || batch.isEmpty) break;
    offset += batch.length;
  }

  return items;
}

/// Tải toàn bộ danh sách [protocol.Category] từ server theo từng trang [pageSize].
Future<List<protocol.Category>> fetchAllCategories(
  protocol.Client client, {
  int pageSize = 100,
}) async {
  final categories = <protocol.Category>[];
  var offset = 0;

  while (true) {
    final batch = await client.category.search(
      limit: pageSize,
      offset: offset,
    );
    categories.addAll(batch);
    if (batch.length < pageSize || batch.isEmpty) break;
    offset += batch.length;
  }

  return categories;
}

/// Ánh xạ `foodItemId.uuid -> Category` đầu tiên bằng cách gọi song song từng danh mục.
Future<Map<String, protocol.Category>> fetchPrimaryCategoryByFoodId(
  protocol.Client client,
  List<protocol.Category> categories,
) async {
  final validCategories = categories.where((c) => c.id != null).toList();
  if (validCategories.isEmpty) return const {};

  final pairs = await Future.wait(
    validCategories.map((category) async {
      try {
        final foods = await client.category.listFoodItems(category.id!);
        return (category, foods);
      } catch (_) {
        return (category, const <protocol.FoodItem>[]);
      }
    }),
  );

  final map = <String, protocol.Category>{};
  for (final (category, foods) in pairs) {
    for (final food in foods) {
      final foodId = food.id?.uuid;
      if (foodId == null) continue;
      map.putIfAbsent(foodId, () => category);
    }
  }
  return map;
}
