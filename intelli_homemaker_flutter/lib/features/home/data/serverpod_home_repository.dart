import '../../fridge/data/fridge_repository.dart';
import '../../meal_plan/data/meal_plan_repository.dart';
import '../../settings/data/settings_repository.dart';
import '../../tasks/data/task_repository.dart';
import '../../tasks/domain/task_item.dart';
import '../domain/home_summary.dart';
import 'home_repository.dart';

/// Repository tổng quan trang chủ tổng hợp dữ liệu thời gian thực từ các Serverpod Repositories.
class ServerpodHomeRepository implements HomeRepository {
  ServerpodHomeRepository({
    required TaskRepository taskRepository,
    required FridgeRepository fridgeRepository,
    required MealPlanRepository mealPlanRepository,
    required SettingsRepository settingsRepository,
  })  : _taskRepo = taskRepository,
        _fridgeRepo = fridgeRepository,
        _mealPlanRepo = mealPlanRepository,
        _settingsRepo = settingsRepository;

  final TaskRepository _taskRepo;
  final FridgeRepository _fridgeRepo;
  final MealPlanRepository _mealPlanRepo;
  final SettingsRepository _settingsRepo;

  @override
  Future<HomeSummary> loadSummary(DateTime date) async {
    final profile = await _settingsRepo.getProfile();
    final personalTasks = await _taskRepo.getTasks(TaskScope.personal);
    final familyTasks = await _taskRepo.getTasks(TaskScope.family);

    final openTaskCount =
        personalTasks.where((t) => !t.isDone).length +
        familyTasks.where((t) => !t.isDone).length;

    final fridgeItems = await _fridgeRepo.getFridgeItems();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final expiringItems = fridgeItems.where((item) {
      if (item.expiryDate == null) return false;
      final exp = DateTime(
        item.expiryDate!.year,
        item.expiryDate!.month,
        item.expiryDate!.day,
      );
      final diff = exp.difference(today).inDays;
      return diff <= 3;
    }).toList();

    final useSoonSummaries = expiringItems.map((item) {
      final exp = DateTime(
        item.expiryDate!.year,
        item.expiryDate!.month,
        item.expiryDate!.day,
      );
      final days = exp.difference(today).inDays;
      return ExpiringItemSummary(
        name: item.name,
        daysUntilExpiry: days,
      );
    }).toList();

    final plannedMeals = await _mealPlanRepo.getPlanForDate(date);
    final availableDishes = await _mealPlanRepo.getAvailableDishes();
    final dishMap = {for (final d in availableDishes) d.id: d};

    final upNextMeals = plannedMeals.map((planned) {
      final dish = dishMap[planned.dishId];
      return PlannedMealSummary(
        dishName: dish?.name ?? 'Món ăn',
        mealType: planned.mealType.label,
        time: dish != null ? '${dish.preparationMinutes} phút' : null,
      );
    }).toList();

    return HomeSummary(
      userName: profile.name,
      openTaskCount: openTaskCount,
      expiringFoodCount: expiringItems.length,
      mealsTodayCount: plannedMeals.length,
      useSoonItems: useSoonSummaries,
      upNextMeals: upNextMeals,
    );
  }
}
