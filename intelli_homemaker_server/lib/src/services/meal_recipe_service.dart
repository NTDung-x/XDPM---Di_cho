import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Nghiệp vụ công thức nấu ăn ([MealRecipe]).
///
/// Bảng `meal_recipe` lưu nguyên liệu và các bước dưới dạng JSON, trong đó mỗi
/// nguyên liệu nhúng cả [FoodItem] và [MeasuringUnit]. Vì vậy khi tạo công
/// thức, service luôn đọc lại [FoodItem]/[MeasuringUnit] từ database và lưu bản
/// chụp chính xác, không tin dữ liệu client gửi lên.
class MealRecipeService {
  static const int maxStepLength = 2000;

  Future<MealRecipe> create(Session session, MealRecipe recipe) async {
    if (recipe.ingredients.isEmpty) {
      throw const ValidationException('Công thức cần ít nhất một nguyên liệu.');
    }
    if (recipe.step.isEmpty) {
      throw const ValidationException('Công thức cần ít nhất một bước.');
    }

    final ingredients = await _resolveIngredients(session, recipe.ingredients);
    final steps = _cleanSteps(recipe.step);

    // Cố ý bỏ id/createdAt do client gửi; database tự sinh.
    return MealRecipe.db.insertRow(
      session,
      MealRecipe(ingredients: ingredients, step: steps),
    );
  }

  Future<MealRecipe?> getById(Session session, UuidValue id) {
    return MealRecipe.db.findById(session, id);
  }

  /// Công thức mới nhất trước.
  Future<List<MealRecipe>> list(
    Session session, {
    int? limit,
    int? offset,
  }) {
    return MealRecipe.db.find(
      session,
      // id là UUIDv7 (tăng theo thời gian): làm tiêu chí phụ khi createdAt trùng
      // (các dòng cùng transaction có cùng CURRENT_TIMESTAMP).
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
  }

  Future<List<FoodItemInstance>> _resolveIngredients(
    Session session,
    List<FoodItemInstance> requested,
  ) async {
    final foodIds = <UuidValue>{};
    final unitIds = <UuidValue>{};

    for (final item in requested) {
      final foodId = item.foodItem?.id;
      if (foodId == null) {
        throw const ValidationException('Mỗi nguyên liệu cần có thực phẩm.');
      }
      if (!item.quantity.isFinite || item.quantity <= 0) {
        throw const ValidationException('Số lượng nguyên liệu phải lớn hơn 0.');
      }
      foodIds.add(foodId);

      final unitId = item.measuringUnit?.id;
      if (unitId != null) unitIds.add(unitId);
    }

    final foods = {
      for (final f in await FoodItem.db.find(
        session,
        where: (t) => t.id.inSet(foodIds),
      ))
        f.id!.uuid: f,
    };
    final units = unitIds.isEmpty
        ? <String, MeasuringUnit>{}
        : {
            for (final u in await MeasuringUnit.db.find(
              session,
              where: (t) => t.id.inSet(unitIds),
            ))
              u.id!.uuid: u,
          };

    return [
      for (final item in requested)
        FoodItemInstance(
          foodItem: _lookup(foods, item.foodItem!.id!, 'Thực phẩm'),
          quantity: item.quantity,
          measuringUnit: item.measuringUnit?.id == null
              ? null
              : _lookup(units, item.measuringUnit!.id!, 'Đơn vị đo'),
        ),
    ];
  }

  T _lookup<T>(Map<String, T> byId, UuidValue id, String label) {
    final found = byId[id.uuid];
    if (found == null) {
      throw ValidationException('$label không tồn tại: ${id.uuid}.');
    }
    return found;
  }

  List<MealRecipeStep> _cleanSteps(List<MealRecipeStep> requested) {
    return [
      for (final step in requested)
        MealRecipeStep(description: _validateStep(step.description)),
    ];
  }

  String _validateStep(String? description) {
    final text = description?.trim() ?? '';
    if (text.isEmpty) {
      throw const ValidationException('Mô tả bước không được để trống.');
    }
    if (text.length > maxStepLength) {
      throw const ValidationException(
        'Mô tả bước tối đa $maxStepLength ký tự.',
      );
    }
    return text;
  }
}
