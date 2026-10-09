# Fridge and Meal Plan UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:executing-plans` or `superpowers:subagent-driven-development` to implement this plan task by task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Hoàn thiện Fridge grid và Meal Plan Flutter UI theo Figma, dùng shell 5 tab và mock repositories, tái sử dụng component branch có chọn lọc.

**Architecture:** Giữ Fridge feature boundary hiện tại, bỏ 2.5D domain/presentation và chuyển Fridge sang grid/filter/search. Tạo `features/meal_plan` với immutable domain model, repository, in-memory mock và `ChangeNotifier` controller; shell inject hai repository vào các feature. Widget chỉ render model và gọi callback/controller, không phụ thuộc model mock branch.

**Tech Stack:** Flutter/Dart constraints hiện có trong `intelli_homemaker_flutter/pubspec.yaml`, Material 3, `ChangeNotifier`, `flutter_test`; không thêm package.

**Spec:** `docs/superpowers/specs/2026-10-09-fridge-meal-plan-ui-design.md`

## Global Constraints

- App shell có 5 tab: Home, Tasks, Fridge, Plan, Settings; chỉ Fridge và Plan hoàn thiện trong slice này; các tab còn lại là placeholder rõ ràng.
- Fridge dùng grid 2 cột, category filter, search, catalog-only add, detail và edit; không có mode 2.5D, zone, placement hoặc drag/drop.
- Meal Plan có date selector, Breakfast/Lunch/Dinner, dish picker, add/remove theo ngày và meal type.
- Dữ liệu feature dùng mock repository trong bộ nhớ; không thêm Serverpod endpoint, protocol model, migration, notification API hoặc backend persistence.
- Không tạo/sửa tên, ảnh, category hoặc unit của food catalog trong flow Fridge; form chỉ sửa field inventory được phép.
- Tái dùng presentation từ `origin/component` có chọn lọc; không merge nguyên branch, không giữ model `Food`/`Dish` hoặc `MainLayout` placeholder của branch.
- Dùng `lib/shared/` tokens/components hiện có; giữ project UI copy tiếng Việt; không thêm dependency.
- Mọi screen chính có loading, error/retry, empty/no-result state phù hợp; keyboard, safe area, scroll và touch target >= 48 dp được kiểm tra.
- Chưa đổi Serverpod data/API contract. Giữ auth/bootstrap trong `lib/main.dart`.

---

## File map

### Modify — existing Fridge and app shell

- `intelli_homemaker_flutter/lib/app/app_shell.dart` — 5-tab shell, giữ Fridge/Meal Plan controller trong app lifetime, route nội bộ tới reminders.
- `intelli_homemaker_flutter/lib/features/fridge/domain/fridge_item.dart` — bỏ zone/placement fields sau khi xác nhận không có consumer ngoài cabinet UI.
- `intelli_homemaker_flutter/lib/features/fridge/domain/fridge_item_draft.dart` — bỏ zone/placement fields cùng model item.
- `intelli_homemaker_flutter/lib/features/fridge/domain/fridge_zone.dart` — xóa nếu sau khi dọn cabinet/reminder không còn feature consumer.
- `intelli_homemaker_flutter/lib/features/fridge/domain/fridge_view_mode.dart` — xóa list/cabinet enum và toàn bộ references.
- `intelli_homemaker_flutter/lib/features/fridge/data/fridge_repository.dart` — giữ catalog/list/add/update/preferences contract; không thêm delete hoặc API contract mới.
- `intelli_homemaker_flutter/lib/features/fridge/data/mock_fridge_repository.dart` — xóa zone/placement fixtures, giữ fixture expiry/category và catalog ownership.
- `intelli_homemaker_flutter/lib/features/fridge/application/fridge_controller.dart` — bỏ mode/move state; thêm category state/derived filter nếu chưa có.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/fridge_screen.dart` — grid layout theo Figma, filter/search, states, catalog add, detail/edit.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_item_card.dart` — card/grid rendering, expiry text status, semantics.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_search_dropbar.dart` — giữ nếu hợp với layout/search contract; chỉnh interface nếu cần.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/catalog_food_picker_sheet.dart` — chỉ list catalog foods; xử lý duplicate theo repository.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_item_editor_sheet.dart` — giữ field inventory cho add/edit, không cho tạo catalog food.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/reminder_card.dart` — bỏ cabinet-zone/location rendering; giữ expiry metadata.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/reminders_screen.dart` — giữ reminders trên chung controller; chỉnh callback quay về Fridge nếu cần.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_2_5d_view.dart`, `fridge_cabinet_painter.dart`, `fridge_item_sprite.dart`, `fridge_mode_switcher.dart` — xóa sau khi references/tests được dọn.
- `intelli_homemaker_flutter/test/features/fridge/fridge_controller_test.dart`, `fridge_screen_test.dart`, `catalog_picker_and_editor_test.dart`, `fridge_cabinet_test.dart` — cập nhật hoặc xóa test cabinet, thêm coverage grid/filter.
- `intelli_homemaker_flutter/test/app/app_shell_test.dart` — 5-tab navigation and state retention.

### Create — Meal Plan feature

- `intelli_homemaker_flutter/lib/features/meal_plan/domain/meal_type.dart` — enum `breakfast`, `lunch`, `dinner` với label UI.
- `intelli_homemaker_flutter/lib/features/meal_plan/domain/meal_dish.dart` — immutable recipe/dish display metadata cho plan picker/card.
- `intelli_homemaker_flutter/lib/features/meal_plan/domain/planned_meal.dart` — immutable association giữa local calendar date, meal type và dish.
- `intelli_homemaker_flutter/lib/features/meal_plan/data/meal_plan_repository.dart` — async read/add/remove contract.
- `intelli_homemaker_flutter/lib/features/meal_plan/data/mock_meal_plan_repository.dart` — in-memory dishes/plans; duplicate guard theo date + meal type + dish ID.
- `intelli_homemaker_flutter/lib/features/meal_plan/application/meal_plan_controller.dart` — selected date, dishes, selected-day plan, loading/error and mutation state.
- `intelli_homemaker_flutter/lib/features/meal_plan/presentation/meal_plan_screen.dart` — APP-025 shell, calendar/date header and three sections.
- `intelli_homemaker_flutter/lib/features/meal_plan/presentation/widgets/meal_plan_calendar.dart` — adapt `origin/component` date control to selectedDate/onDateSelected/datesWithPlans contract and update when widget input changes.
- `intelli_homemaker_flutter/lib/features/meal_plan/presentation/widgets/meal_plan_section.dart` — adapt section to enum and typed callbacks.
- `intelli_homemaker_flutter/lib/features/meal_plan/presentation/widgets/meal_plan_dish_card.dart` — adapt dish card, add remove confirmation/feedback and image fallback.
- `intelli_homemaker_flutter/lib/features/meal_plan/presentation/widgets/meal_plan_add_form.dart` — adapt dish picker, search-free initial version, suggested/added state, and selection callback.
- `intelli_homemaker_flutter/assets/images/meal_plan/pancakes.jpg`, `power_bowl.jpg`, `pasta.jpg` — ảnh fixture được copy từ design adaptation.
- `intelli_homemaker_flutter/pubspec.yaml` — đăng ký thư mục ảnh Meal Plan, không thêm package.
- `intelli_homemaker_flutter/test/features/meal_plan/meal_plan_controller_test.dart`, `meal_plan_screen_test.dart`, `meal_plan_components_test.dart` — controller, component and flow coverage.

### Modify — source-of-truth docs

- `docs/03.design/04.screen/APP-013-fridge-inventory-reminders.md` — align APP-013/shell/references with accepted design; retain reminder requirements, remove obsolete 2.5D residue.
- `docs/03.design/04.screen/figma-make-adaptation.md` — record approved 5-tab shell choice and distinguish active Fridge/Plan surfaces from remaining placeholder tabs.
- `docs/03.design/02.user-flow/figma-make-adaptation.md` — align FLOW-013/FLOW-019 in-scope interactions and state persistence boundaries.
- `docs/06.traceability/screen_function_api_matrix.md` — map Fridge and Meal Plan implementation/tests; retain explicit API/model gaps.
- `docs/04.technical/01.architecture/flutter-frontend-architecture-analysis.md` — replace current Fridge 2.5D description with grid target and note Meal Plan UI mock feature. Avoid unrelated architecture rewrite.
- `docs/superpowers/plans/2026-10-01-fridge-inventory-ui.md` — mark old 2.5D implementation plan superseded by this plan; retain history and link new plan.

## Feature Interfaces

### Fridge controller additions

Keep repository methods and existing CRUD/preferences unless code review finds an API mismatch. Add category state without hardcoding Figma English categories:

```dart
String? get selectedCategory; // null means all
List<String> get categories; // distinct category names from catalog
List<FridgeItem> get filteredItems; // search + selected category
void setCategory(String? category);
```

Category lookup uses `FridgeItem.foodId` against `catalogFoods.id`; unknown catalog item is not assigned a fabricated category. Search matches inventory name and note. Category and query are independent and clear independently. Remove `FridgeViewMode` and `moveItem` after all call sites are deleted.

### Meal Plan repository/controller

Use these exact contracts throughout implementation:

```dart
abstract interface class MealPlanRepository {
  Future<List<MealDish>> getAvailableDishes();
  Future<List<PlannedMeal>> getPlanForDate(DateTime date);
  Future<bool> addDish({
    required DateTime date,
    required MealType mealType,
    required String dishId,
  });
  Future<void> removeDish({
    required DateTime date,
    required MealType mealType,
    required String dishId,
  });
}

class MealPlanController extends ChangeNotifier {
  MealPlanController({required MealPlanRepository repository});

  DateTime get selectedDate; // date-only, local calendar
  List<MealDish> get availableDishes;
  List<PlannedMeal> get selectedDayPlan;
  bool get isLoading;
  String? get errorMessage;
  Set<DateTime> get datesWithPlans;

  Future<void> load();
  Future<void> selectDate(DateTime date);
  Future<void> retry();
  Future<bool> addDish(MealType mealType, String dishId);
  Future<void> removeDish(MealType mealType, String dishId);
}
```

`MealDish` fields: `id`, `name`, `MealType suggestedMealType`, `int preparationMinutes`, nullable `DateTime lastUsed`, and nullable bundled `String imageAssetPath`. `PlannedMeal` fields: date-only `DateTime date`, `MealType mealType`, `String dishId`; screen resolves `dishId` against available dishes. Repository normalizes all dates to local year/month/day before keying; same dish may appear in different meal slots or dates. `addDish` returns `false` only for duplicate dish within the same date/meal slot. `removeDish` is idempotent for a missing association. Controller mutation failure preserves selectedDayPlan and sets error state.

Construct `MealPlanController` with injected repository in `AppShell`; call `load()` once, keep selected date across tab switches, dispose with shell. Widgets consume controller read-only state and call methods. No dish image network requests; use bundled app assets or icon fallback.

---

## Tasks

### Task 1: Refresh source-of-truth docs and supersede 2.5D plan

**Files:** modify the six documentation files listed above; no Flutter code.

**Consumes:** approved dev-spec.

**Produces:** docs identify the approved five-tab shell, active APP-013/APP-025 scope, mock data boundary, test coverage IDs and removal of the obsolete cabinet mode.

- [ ] Update APP-013 to state grid-only behavior and remove any remaining 2.5D interaction language; preserve reminders/settings and unresolved expiry/API details.
- [ ] Update Figma screen catalog to identify APP-025 Meal Plan as in-scope UI and other three shell destinations as placeholders for this slice.
- [ ] Update FLOW-013 and FLOW-019 to include filter/search, add/edit catalog inventory, date select, add/remove dish, retry and mock-only persistence.
- [ ] Update traceability rows for APP-013/014/015/025 and link their current/new Flutter tests; do not invent `REQ`, `API` or `DB` identifiers.
- [ ] Update architecture inventory to remove 2.5D as current target and describe Meal Plan mock feature; leave unrelated slices untouched.
- [ ] Add a superseded notice and link in the 2026-10-01 plan; do not rewrite its historic task body.
- [ ] Review all changed Markdown links and search changed docs for `2.5D`, `cabinet`, `drag/drop`, `TODO`, `TBD`; any remaining 2.5D mention must explicitly say removed/out-of-scope.

**Deliverable:** docs and new design spec agree before code changes start.

### Task 2: Add Meal Plan domain, repository and controller

**Files:** create the six domain/data/application files above; create `test/features/meal_plan/meal_plan_controller_test.dart`.

**Consumes:** Flutter SDK `ChangeNotifier` and exact contracts in this plan.

**Produces:** controller initialized through `MealPlanRepository`, local-date selection, mock fixtures and observable loading/error/add/remove states.

- [ ] Write a controller test proving `load()` exposes available dishes and plan for injected date.
- [ ] Run `flutter test test/features/meal_plan/meal_plan_controller_test.dart --plain-name "load exposes dishes and selected day plan"`; expect failure before implementation.
- [ ] Use this test shape with a fake `MealPlanRepository` that returns a fixture:

```dart
test('load exposes dishes and selected day plan', () async {
  final controller = MealPlanController(repository: repository);
  await controller.load();
  expect(controller.availableDishes.map((dish) => dish.id), ['dish_1']);
  expect(controller.selectedDayPlan.map((meal) => meal.dishId), ['dish_1']);
  expect(controller.isLoading, isFalse);
  controller.dispose();
});
```

- [ ] Define immutable `MealType`, `MealDish`, and `PlannedMeal` with equality by stable IDs/value fields as appropriate; normalize plan dates to local date-only.
- [ ] Define `MealPlanRepository` exactly as above; implement in-memory repository with at least one fixture for each meal type, one empty day, and one day with multiple planned meals.
- [ ] Write tests for selecting a different day, duplicate add returning false, successful add/remove, and repository exception preserving plan and exposing retryable error.
- [ ] Implement controller with `load`, `selectDate`, `retry`, `addDish`, and `removeDish`; prevent stale async date response from replacing the newer selected date.
- [ ] Run `flutter test test/features/meal_plan/meal_plan_controller_test.dart`; expect all tests pass.
- [ ] Run `dart format` on created Dart files; commit the independently working domain/data deliverable.

**Deliverable:** UI-independent Meal Plan flow contract verified against the mock repository.

### Task 3: Remove cabinet-only Fridge state

**Files:** modify Fridge domain, mock repository and controller; update `fridge_controller_test.dart`; delete cabinet tests and cabinet-only widget files after reference scan.

**Consumes:** current inventory/catalog/reminder functionality.

**Produces:** Fridge controller exposes no mode or item-placement API; model retains only data used by inventory, editor and reminders.

- [ ] Search all Flutter source/tests for `FridgeViewMode`, `FridgeZone`, `moveItem`, `fridge_2_5d_view`, `FridgeCabinetPainter`, `FridgeItemSprite`, `zone`, `zIndex`, `.x`, `.y`; classify every hit before deletion.
- [ ] Update/replace controller test to assert loading, search, add, update and reminder preferences still behave without placement fields.
- [ ] Run `flutter test test/features/fridge/fridge_controller_test.dart`; expect failures for old mode/placement assertions before cleanup.
- [ ] Remove `selectedMode`, `setMode`, `moveItem`, placement fields and `FridgeViewMode`; remove `FridgeZone` if no remaining consumer.
- [ ] Update mock fixtures and drafts to use only `foodId`, optional quantity/expiry, note and display metadata.
- [ ] Remove zone/placement controls and values from `fridge_item_editor_sheet.dart`, `fridge_item_card.dart`, and `reminder_card.dart`; retain reminder expiry data.
- [ ] Delete `fridge_2_5d_view.dart`, `fridge_cabinet_painter.dart`, `fridge_item_sprite.dart`, `fridge_mode_switcher.dart`, and `fridge_cabinet_test.dart` after compile-reference search returns no consumers.
- [ ] Run `flutter test test/features/fridge/fridge_controller_test.dart`; expect pass and no placement symbols in feature/test source.
- [ ] Format changed Dart files; commit the Fridge state cleanup.

**Deliverable:** one grid-ready Fridge state model with no cabinet-only API.

### Task 4: Implement Fridge grid, search and category filter

**Files:** modify `fridge_controller.dart`, `fridge_screen.dart`, Fridge card/search widgets and `test/features/fridge/fridge_screen_test.dart`; add focused widget tests if needed.

**Consumes:** controller items/catalog/filter state; adapt `origin/component` `FoodFilterBar` and `FoodCard` presentation.

**Produces:** APP-013 grid, independent category/search filtering, empty/no-result/error/loading states and card detail navigation.

- [ ] Write widget tests for two-column grid, changing category, searching, empty inventory and no-result clear action.
- [ ] Run focused `flutter test test/features/fridge/fridge_screen_test.dart`; expect failures for missing grid/filter.
- [ ] Add controller category getter/setter/derived filter using catalog category by `foodId`; `null` means All; unknown category remains unavailable rather than guessed.
- [ ] Add a controller test proving category and query compose and clear independently:

```dart
controller.setCategory('Rau củ');
controller.setSearchQuery('cà');
expect(controller.filteredItems.map((item) => item.id), ['item_tomato']);
controller.setSearchQuery('');
expect(controller.filteredItems.every((item) => item.foodId != 'food_milk'), isTrue);
controller.setCategory(null);
expect(controller.filteredItems.length, controller.items.length);
```

- [ ] Adapt `FoodFilterBar` source from `origin/component` into Fridge presentation; labels come from domain catalog categories, all callbacks typed, horizontal scroll retained.
- [ ] Adapt `FoodCard` source to take `FridgeItem`, catalog metadata/category, and `VoidCallback onTap`; display two-column responsive card, optional quantity/unit, and expiry label with text plus color.
- [ ] Replace list/mode layout with `GridView` (two columns at 390 dp baseline), Figma heading, search, category pills, Add Food CTA and bottom padding above navigation.
- [ ] Implement distinct loading, inventory-empty and filter-empty states. Filter-empty clear action clears query and category; clearing one control independently preserves the other.
- [ ] Implement category/search tests, including expired/today/future/no-expiry label and unknown category fallback.
- [ ] Run focused tests and `flutter test test/features/fridge/fridge_screen_test.dart`; expect pass.
- [ ] Format files and commit the APP-013 grid deliverable.

**Deliverable:** searchable/filterable inventory grid, visually derived from component branch and Figma.

### Task 5: Complete Fridge catalog add/edit integration

**Files:** modify picker/editor and related tests under `test/features/fridge/`.

**Consumes:** existing `FridgeRepository`, `FoodCatalogItem`, `FridgeItemDraft`, controller add/update methods.

**Produces:** catalog-only add/edit loop connected from grid and item detail.

- [ ] Add tests proving picker lists catalog items, existing inventory food cannot be duplicated, selecting existing item opens edit, and catalog fields are read-only in editor.
- [ ] Run `flutter test test/features/fridge/catalog_picker_and_editor_test.dart`; expect failures for any missing behavior.
- [ ] Verify picker search scans catalog only, not inventory, and only a selected catalog item can open add editor.
- [ ] Remove any custom name/category/unit/image creation affordance; show quantity only when catalog `tracksQuantity`.
- [ ] Keep expiry/note fields, validate quantity as positive numeric when shown, preserve form draft on repository exception/duplicate result, show progress and close only after successful save.
- [ ] Keep detail→edit flow and existing reminder item→edit behavior; no delete button because repository/API has no delete contract.
- [ ] Run `flutter test test/features/fridge/catalog_picker_and_editor_test.dart test/features/fridge/reminders_screen_test.dart`; expect pass.
- [ ] Format changed files and commit the add/edit loop.

**Deliverable:** full catalog-owned inventory flow from grid without creating a separate food catalog.

### Task 6: Build Meal Plan presentation from component branch

**Files:** create Meal Plan presentation screen/widgets and `test/features/meal_plan/meal_plan_components_test.dart`, `meal_plan_screen_test.dart`.

**Consumes:** `MealPlanController`; adapt `meal_plan_calendar.dart`, `meal_plan_section.dart`, `meal_plan_dish_card.dart`, `meal_plan_add_form.dart` from `origin/component`.

**Produces:** APP-025 day view with three meal sections, date selection, picker, add/remove and state UI.

- [ ] Add component tests for calendar selected date callback, section empty action, dish card remove action, and picker selected/suggested/added states.
- [ ] Run `flutter test test/features/meal_plan/meal_plan_components_test.dart`; expect failure before widgets exist.
- [ ] Adapt component sources into `features/meal_plan/presentation/widgets/`; replace `Dish` parameters with `MealDish`/`PlannedMeal`, strings with `MealType`, and function fields with `ValueChanged`/`VoidCallback`.
- [ ] Fix calendar `didUpdateWidget` handling so parent date changes re-center/update visible dates; date comparison uses local year/month/day, not `DateTime` object identity.
- [ ] Implement `MealPlanScreen`: app bar title, month heading and previous/next controls, seven-day strip, selected date heading, Breakfast/Lunch/Dinner sections, Add Dish actions and scrollable content.
- [ ] Use typed dish image asset with `Image.asset` error fallback icon. Copy only referenced prototype food photos into `intelli_homemaker_flutter/assets/images/meal_plan/` and register them in `pubspec.yaml`; avoid network image requests.
- [ ] Copy `docs/03.design/assets/figma-adaptation/photos/pancakes.jpg`, `power-bowl.jpg`, and `pasta.jpg` to the exact asset paths listed in File map; assign fixture dishes to these assets and use icon fallback for remaining dishes.
- [ ] Connect each meal section picker to available dishes. Show added status for dish already in current date/meal, suggested status for matching `suggestedMealType`, disable duplicates and add via controller only after selection.
- [ ] Add remove confirmation and invoke controller; mutation error keeps item and shows error feedback. Empty/loading/error/retry are keyed to selected date.
- [ ] Write screen tests for choosing date, each of three meal sections, add/remove, duplicate guard, error retry preserving selected date, safe scrolling and no network images.
- [ ] Run `flutter test test/features/meal_plan`; expect pass.
- [ ] Format files, verify pubspec asset paths resolve, and commit APP-025.

**Deliverable:** Meal Plan screen follows Figma layout and existing components while consuming feature-owned model/controller.

### Task 7: Compose five-tab shell and preserve Fridge navigation

**Files:** modify `app_shell.dart`, `main.dart` only if repository injection requires it; update `test/app/app_shell_test.dart`.

**Consumes:** `FridgeController`/`FridgeRepository`, `MealPlanController`/`MealPlanRepository`, existing reminder/settings screens.

**Produces:** Fridge, Plan, Home, Tasks, Settings destinations; reminders remain reachable from Fridge and preserve same controller state.

- [ ] Add shell widget tests for labels/order of five tabs, Fridge initial tab, Plan tab, and placeholder labels for Home/Tasks/Settings.
- [ ] Add a state-retention test: enter search text in Fridge, switch to Plan and back; Fridge query remains. Change selected date in Plan, switch away/back; selected date remains.
- [ ] Run `flutter test test/app/app_shell_test.dart`; expect failures for two-tab shell.
- [ ] Update `AppShell` constructor to require both `FridgeRepository` and `MealPlanRepository`; create and dispose one controller per feature for shell lifetime; load each exactly once.
- [ ] Build five-destination `NavigationBar` in prototype order; wire Fridge index 2 and Meal Plan index 3, use clear placeholder widgets for other indexes.
- [ ] Add a Fridge `onOpenReminders` callback and wire the existing reminder-count action to push `RemindersScreen` with the same `FridgeController`; do not add a sixth navigation destination.
- [ ] Keep Reminder Settings reachable from `RemindersScreen`; back from settings returns to reminders, back from reminders returns to Fridge without recreating controllers.
- [ ] Update `main.dart` to inject `MockFridgeRepository` and `MockMealPlanRepository`; preserve `WidgetsFlutterBinding`, `initializeClient()` and existing auth/bootstrap behavior.
- [ ] Run `flutter test test/app/app_shell_test.dart test/features/fridge/reminders_screen_test.dart`; expect pass.
- [ ] Format changed files and commit shell integration.

**Deliverable:** running app reaches completed Fridge and Meal Plan surfaces through approved five-tab shell.

### Task 8: Regression, accessibility and stale-reference cleanup

**Files:** remaining Fridge/Meal Plan tests and any Flutter references missed in earlier steps.

**Consumes:** completed screen and shell flows.

**Produces:** clean Flutter analyze/test baseline for this slice and no active 2.5D references.

- [ ] Run `rg -n "FridgeViewMode|FridgeZone|moveItem|fridge_2_5d_view|FridgeCabinetPainter|FridgeItemSprite|FridgeModeSwitcher" intelli_homemaker_flutter/lib intelli_homemaker_flutter/test`; expect no active-source references.
- [ ] Run `flutter analyze` from `intelli_homemaker_flutter/`; expect no new diagnostics. Fix diagnostics in changed files only.
- [ ] Run `flutter test` from `intelli_homemaker_flutter/`; expect existing shared/auth tests and new Fridge/Meal Plan tests pass.
- [ ] Review 390×844 viewport, keyboard-open search/editor, long grid/plan scrolling, safe area, text scaling, semantics labels and 48 dp minimum target for primary controls.
- [ ] Confirm all mutation feedback follows repository result; mock state is not described as cross-session/server saved.
- [ ] Run `git diff --check` and doc consistency search for five-tab decision, grid-only Fridge, mock Meal Plan and no API/DB change.
- [ ] Record exact commands/results in the task report; don't claim checks not run.

**Deliverable:** clean five-tab UI slice with current docs and tests aligned.

## Later Phase — separate Serverpod design

No task in this plan creates real APIs. Before adding persistence, define approved product requirements and API/model contracts for inventory expiry semantics, meal plan ownership/timezone, duplicate rules, authorization and household boundaries. Then create separate `API-XXX`/`DB-XXX` design and migration plan; never hand-edit generated client/server code.

## Plan self-review

- **Spec coverage:** AC-FR-01/02/03/04/05 map to Tasks 4, 5 and 7; AC-FR-06 maps to Tasks 5 and 7; AC-MP-01/02/03/04 map to Tasks 2 and 6; AC-SH-01 maps to Task 7; AC-A11Y-01 maps to Tasks 4, 6 and 8.
- **No obsolete behavior:** cabinet test/view/domain are deleted in Task 3; remaining references are explicitly searched in Task 8.
- **Contract consistency:** Meal Plan repository/controller signatures in Task 2 match screen, picker and shell tasks; duplicate rule keys on `(local date, meal type, dishId)`.
- **No placeholders:** all module boundaries and mock/API scope are explicit. The only placeholders are the three intentionally incomplete shell tabs.
- **Scope:** two independent UI features share only shell navigation/theme; backend and recipe features remain separate.
