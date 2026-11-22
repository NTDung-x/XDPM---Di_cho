import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/string_helper.dart';
import 'package:serverpod/serverpod.dart';

/// Truy vấn danh mục thực phẩm dùng chung ([FoodItem]). Chỉ đọc.
class FoodItemService {
  Future<FoodItem?> getById(Session session, UuidValue id) {
    return FoodItem.db.findById(session, id);
  }

  /// Tìm theo tên, sắp xếp theo tên.
  ///
  /// So khớp không phân biệt hoa thường và dấu tiếng Việt (dùng
  /// [StringHelper]), ví dụ "ca" khớp "Cá hồi". Database không có hàm bỏ dấu
  /// nên khi có [nameQuery], việc lọc và phân trang được làm trong bộ nhớ trên
  /// toàn bộ danh mục. Khi không có [nameQuery], phân trang do database làm.
  Future<List<FoodItem>> search(
    Session session, {
    String? nameQuery,
    int? limit,
    int? offset,
  }) async {
    final query = nameQuery?.trim() ?? '';
    final pageSize = PaginationHelper.limit(limit);
    final start = PaginationHelper.offset(offset);

    if (query.isEmpty) {
      return FoodItem.db.find(
        session,
        orderBy: (t) => t.name,
        limit: pageSize,
        offset: start,
      );
    }

    final all = await FoodItem.db.find(session, orderBy: (t) => t.name);
    return all
        .where((f) => StringHelper.containsNormalized(f.name, query))
        .skip(start)
        .take(pageSize)
        .toList();
  }
}
