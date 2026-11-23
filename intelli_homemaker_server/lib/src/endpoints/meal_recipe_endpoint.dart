import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/meal_recipe_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// API công thức nấu ăn.
///
/// Mọi người dùng đã đăng nhập được tạo và đọc công thức. Hiện không có
/// update/delete: bảng `meal_recipe` không lưu người tạo nên chưa thể giới hạn
/// quyền sửa/xóa theo chủ sở hữu.
class MealRecipeEndpoint extends Endpoint {
  static const int _maxIngredients = 100;
  static const int _maxSteps = 100;

  final MealRecipeService _recipes = MealRecipeService();

  @override
  bool get requireLogin => true;

  /// Tạo công thức. `id` và `createdAt` trong [recipe] bị bỏ qua.
  Future<MealRecipe> create(Session session, MealRecipe recipe) async {
    if (recipe.ingredients.length > _maxIngredients) {
      throw const ValidationException(
        'Công thức tối đa $_maxIngredients nguyên liệu.',
      );
    }
    if (recipe.step.length > _maxSteps) {
      throw const ValidationException('Công thức tối đa $_maxSteps bước.');
    }
    return _recipes.create(session, recipe);
  }

  Future<MealRecipe> getById(Session session, UuidValue id) async {
    final recipe = await _recipes.getById(session, id);
    if (recipe == null) {
      throw const NotFoundException('Công thức không tồn tại.');
    }
    return recipe;
  }

  /// Công thức mới nhất trước. [limit] mặc định 20, tối đa 100.
  Future<List<MealRecipe>> list(
    Session session, {
    int? limit,
    int? offset,
  }) {
    return _recipes.list(session, limit: limit, offset: offset);
  }
}
