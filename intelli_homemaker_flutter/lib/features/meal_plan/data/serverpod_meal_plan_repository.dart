import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../../client.dart' as app_client;
import '../domain/meal_dish.dart';
import '../domain/meal_type.dart';
import '../domain/planned_meal.dart';
import 'meal_plan_repository.dart';

/// Repository kế hoạch bữa ăn kết nối Serverpod Endpoint ([MealPlanEntryEndpoint]).
class ServerpodMealPlanRepository implements MealPlanRepository {
  ServerpodMealPlanRepository({
    this.client,
    this.activeFamilyGroupIdProvider,
  });

  final protocol.Client? client;
  final protocol.UuidValue? Function()? activeFamilyGroupIdProvider;

  protocol.Client get _client => client ?? app_client.client;

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<List<MealDish>> getAvailableDishes() async {
    try {
      final recipes = await _client.mealRecipe.list(limit: 50);
      if (recipes.isNotEmpty) {
        return recipes.map((r) {
          final id = r.id!.uuid;
          return MealDish(
            id: id,
            name: 'Món ăn #${id.substring(0, 6)}',
            suggestedMealType: MealType.lunch,
            preparationMinutes: 25,
          );
        }).toList();
      }

      final foods = await _client.foodItem.search(limit: 20);
      return foods.map((f) {
        final id = f.id!.uuid;
        return MealDish(
          id: id,
          name: f.name,
          suggestedMealType: MealType.lunch,
          preparationMinutes: 20,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<PlannedMeal>> getPlanForDate(DateTime date) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) return const [];

    final target = _normalize(date);

    try {
      final entries = await _client.mealPlanEntry.listByFamily(familyId);
      final result = <PlannedMeal>[];

      for (final entry in entries) {
        if (entry.scheduledAt == null) continue;
        final entryDate = _normalize(entry.scheduledAt!);
        if (entryDate != target) continue;

        final mealType = _parseMealType(entry.description);
        final meals = entry.meals ?? const [];

        if (meals.isEmpty) {
          result.add(
            PlannedMeal(
              date: target,
              mealType: mealType,
              dishId: entry.id!.uuid,
            ),
          );
        } else {
          for (final m in meals) {
            result.add(
              PlannedMeal(
                date: target,
                mealType: mealType,
                dishId: m.id?.uuid ?? entry.id!.uuid,
              ),
            );
          }
        }
      }

      return result;
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<bool> addDish({
    required DateTime date,
    required MealType mealType,
    required String dishId,
  }) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) {
      throw StateError('Chưa chọn nhóm gia đình.');
    }

    final target = _normalize(date);

    final existingPlans = await getPlanForDate(target);
    final alreadyExists = existingPlans.any(
      (p) => p.mealType == mealType && p.dishId == dishId,
    );
    if (alreadyExists) return false;

    final entry = protocol.MealPlanEntry(
      familyGroupId: familyId,
      description: mealType.name,
      scheduledAt: target,
      meals: [
        protocol.MealRecipe(
          id: protocol.UuidValue.fromString(dishId),
          ingredients: const [],
          step: const [],
        ),
      ],
    );

    await _client.mealPlanEntry.create(entry);
    return true;
  }

  @override
  Future<void> removeDish({
    required DateTime date,
    required MealType mealType,
    required String dishId,
  }) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) return;

    final target = _normalize(date);
    final entries = await _client.mealPlanEntry.listByFamily(familyId);

    for (final entry in entries) {
      if (entry.scheduledAt == null) continue;
      if (_normalize(entry.scheduledAt!) == target &&
          _parseMealType(entry.description) == mealType) {
        final matches = (entry.meals ?? []).any(
          (m) => m.id?.uuid == dishId,
        );
        if (matches || entry.id?.uuid == dishId) {
          await _client.mealPlanEntry.delete(entry.id!);
        }
      }
    }
  }

  MealType _parseMealType(String? description) {
    if (description == null) return MealType.lunch;
    final lower = description.toLowerCase();
    if (lower.contains('breakfast') || lower.contains('sáng')) {
      return MealType.breakfast;
    }
    if (lower.contains('dinner') || lower.contains('tối')) {
      return MealType.dinner;
    }
    return MealType.lunch;
  }
}
