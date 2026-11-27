import '../../fridge/data/fridge_repository.dart';
import '../../fridge/data/mock_fridge_repository.dart';
import '../../meal_plan/data/meal_plan_repository.dart';
import '../../meal_plan/data/mock_meal_plan_repository.dart';
import '../../settings/data/mock_settings_repository.dart';
import '../../settings/data/settings_repository.dart';
import '../../tasks/data/mock_task_repository.dart';
import '../../tasks/data/task_repository.dart';
import '../../tasks/domain/task_item.dart';
import '../domain/home_summary.dart';
import 'home_repository.dart';

class MockHomeRepository implements HomeRepository {
  MockHomeRepository({
    TaskRepository? taskRepository,
    FridgeRepository? fridgeRepository,
    MealPlanRepository? mealPlanRepository,
    SettingsRepository? settingsRepository,
  }) : _taskRepo = taskRepository ?? MockTaskRepository(),
       _fridgeRepo = fridgeRepository ?? MockFridgeRepository(),
       _mealPlanRepo = mealPlanRepository ?? MockMealPlanRepository(),
       _settingsRepo = settingsRepository ?? MockSettingsRepository();

  final TaskRepository _taskRepo;
  final FridgeRepository _fridgeRepo;
  final MealPlanRepository _mealPlanRepo;
  final SettingsRepository _settingsRepo;

  @override
  Future<HomeSummary> loadSummary(DateTime date) async {
    final profile = await _settingsRepo.getProfile();
    final personalTasks = await _taskRepo.getTasks(TaskScope.personal);
    final familyTasks = await _taskRepo.getTasks(TaskScope.family);

    final allTasks = [...personalTasks, ...familyTasks];
    final openTasksList = allTasks.where((t) => !t.isDone).toList();
    final openTaskCount = openTasksList.length;

    final openTasksSummaries = openTasksList.take(3).map((t) {
      return TaskSummaryItem(
        id: t.id,
        title: t.title,
        dueDate: t.dueDate,
        assigneeName: t.assignee?.name,
        isDone: t.isDone,
      );
    }).toList();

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
      openTasks: openTasksSummaries,
      useSoonItems: useSoonSummaries,
      upNextMeals: upNextMeals,
    );
  }
}
