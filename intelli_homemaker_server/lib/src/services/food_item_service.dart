import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:serverpod/serverpod.dart';

/// Truy vấn danh mục thực phẩm dùng chung ([FoodItem]). Chỉ đọc.
class FoodItemService {
  Future<FoodItem?> getById(Session session, UuidValue id) {
    return FoodItem.db.findById(session, id);
  }

  /// Tìm theo tên (không phân biệt hoa thường), sắp xếp theo tên.
  ///
  /// Chưa bỏ dấu tiếng Việt: "ca" không khớp "cá". Muốn tìm không dấu cần
  /// thêm cột/extension ở database, nằm ngoài phạm vi task này.
  Future<List<FoodItem>> search(
    Session session, {
    String? nameQuery,
    int? limit,
    int? offset,
  }) {
    final query = nameQuery?.trim() ?? '';

    return FoodItem.db.find(
      session,
      where: query.isEmpty
          ? null
          : (t) => t.name.ilike('%${_escapeLike(query)}%'),
      orderBy: (t) => t.name,
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
  }

  /// Escape ký tự đặc biệt của LIKE để input người dùng chỉ khớp theo nghĩa đen.
  String _escapeLike(String input) {
    return input
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
  }
}
