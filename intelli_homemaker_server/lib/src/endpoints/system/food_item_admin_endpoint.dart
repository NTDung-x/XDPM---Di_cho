import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/system/food_item_service.dart';
import 'package:serverpod/serverpod.dart';

/// API quản trị danh mục thực phẩm: thêm, sửa, xóa.
///
/// Chỉ người dùng có scope [Scope.admin] mới gọi được; người dùng thường chỉ
/// đọc qua `FoodItemEndpoint`. Gán quyền admin cho một tài khoản bằng
/// `AuthServices.instance.authUsers.update(session, authUserId: ..., scopes: {Scope.admin})`.
class FoodItemAdminEndpoint extends Endpoint {
  final FoodItemService _foods = FoodItemService();

  @override
  Set<Scope> get requiredScopes => {Scope.admin};

  Future<FoodItem> create(
    Session session,
    String name, {
    String? description,
  }) {
    return _foods.create(session, name: name, description: description);
  }

  /// Thay thế tên và mô tả của thực phẩm [id].
  Future<FoodItem> update(
    Session session,
    UuidValue id,
    String name, {
    String? description,
  }) {
    return _foods.update(
      session,
      id: id,
      name: name,
      description: description,
    );
  }

  Future<void> delete(Session session, UuidValue id) {
    return _foods.delete(session, id);
  }
}
