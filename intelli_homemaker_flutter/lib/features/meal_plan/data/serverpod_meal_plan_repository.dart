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

  final Set<String> _validRecipeIds = {};
  final Map<String, String> _dishNameById = {};

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<List<MealDish>> getAvailableDishes() async {
    try {
      final dishes = <MealDish>[];

      final recipes = await _client.mealRecipe.list(limit: 50);
      for (final r in recipes) {
        if (r.id == null) continue;
        final id = r.id!.uuid;
        _validRecipeIds.add(id);
        final name = 'Công thức món #${id.substring(0, 6)}';
        _dishNameById[id] = name;
        dishes.add(
          MealDish(
            id: id,
            name: name,
            suggestedMealType: MealType.lunch,
            preparationMinutes: 25,
          ),
        );
      }

      final foods = await _client.foodItem.search(limit: 50);
      for (final f in foods) {
        if (f.id == null) continue;
        final id = f.id!.uuid;
        _dishNameById[id] = f.name;
        dishes.add(
          MealDish(
            id: id,
            name: f.name,
            suggestedMealType: MealType.lunch,
            preparationMinutes: 20,
          ),
        );
      }

      return dishes;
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
            final dId =
                m.id?.uuid ??
                (m.ingredients.isNotEmpty &&
                        m.ingredients.first.foodItem?.id != null
                    ? m.ingredients.first.foodItem!.id!.uuid
                    : entry.id!.uuid);
            result.add(
              PlannedMeal(
                date: target,
                mealType: mealType,
                dishId: dId,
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

    protocol.MealRecipe newRecipe;
    if (_validRecipeIds.contains(dishId)) {
      newRecipe = protocol.MealRecipe(
        id: protocol.UuidValue.fromString(dishId),
        ingredients: const [],
        step: const [],
      );
    } else {
      newRecipe = protocol.MealRecipe(
        id: null,
        ingredients: [
          protocol.FoodItemInstance(
            quantity: 1,
            foodItem: protocol.FoodItem(
              id: protocol.UuidValue.fromString(dishId),
              name: _dishNameById[dishId] ?? 'Món ăn',
            ),
          ),
        ],
        step: const [],
      );
    }

    final entries = await _client.mealPlanEntry.listByFamily(familyId);
    protocol.MealPlanEntry? matchingEntry;

    for (final e in entries) {
      if (e.scheduledAt != null &&
          _normalize(e.scheduledAt!) == target &&
          _parseMealType(e.description) == mealType) {
        matchingEntry = e;
        break;
      }
    }

    if (matchingEntry != null) {
      final currentMeals = List<protocol.MealRecipe>.from(
        matchingEntry.meals ?? const [],
      );
      currentMeals.add(newRecipe);
      final updated = matchingEntry.copyWith(meals: currentMeals);
      await _client.mealPlanEntry.update(updated);
    } else {
      final entry = protocol.MealPlanEntry(
        familyGroupId: familyId,
        description: mealType.name,
        scheduledAt: target,
        meals: [newRecipe],
      );
      await _client.mealPlanEntry.create(entry);
    }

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
        final currentMeals = entry.meals ?? const [];

        bool matchesMeal(protocol.MealRecipe m) {
          if (m.id?.uuid == dishId) return true;
          if (m.ingredients.isNotEmpty &&
              m.ingredients.first.foodItem?.id?.uuid == dishId) {
            return true;
          }
          return false;
        }

        final matches = currentMeals.any(matchesMeal);
        if (matches) {
          final remainingMeals = currentMeals
              .where((m) => !matchesMeal(m))
              .toList();
          if (remainingMeals.isEmpty) {
            await _client.mealPlanEntry.delete(entry.id!);
          } else {
            final updated = entry.copyWith(meals: remainingMeals);
            await _client.mealPlanEntry.update(updated);
          }
        } else if (entry.id?.uuid == dishId) {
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
