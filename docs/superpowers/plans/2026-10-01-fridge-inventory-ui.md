# Fridge Inventory UI Implementation Plan

> [!WARNING]
> **Káº¾ HOáº CH NÃ€Y ÄÃƒ ÄÆ¯á»¢C THAY THáº¾ (SUPERSEDED):** Káº¿ hoáº¡ch triá»ƒn khai giao diá»‡n tá»§ láº¡nh 2.5D nÃ y Ä‘Ã£ Ä‘Æ°á»£c thay tháº¿ hoÃ n toÃ n bá»Ÿi [`2026-10-09-fridge-meal-plan-ui.md`](2026-10-09-fridge-meal-plan-ui.md). ToÃ n bá»™ mode 2.5D vÃ  cabinet view Ä‘Ã£ bá»‹ loáº¡i bá» Ä‘á»ƒ chuyá»ƒn sang Grid hai cá»™t vÃ  bá»• sung Meal Plan UI theo quyáº¿t Ä‘á»‹nh thiáº¿t káº¿ má»›i. Pháº§n ná»™i dung bÃªn dÆ°á»›i Ä‘Æ°á»£c lÆ°u giá»¯ nguyÃªn váº¹n cho má»¥c Ä‘Ã­ch tham chiáº¿u lá»‹ch sá»­.

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:executing-plans` or `superpowers:subagent-driven-development` to implement this plan task by task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Dá»±ng giao diá»‡n Flutter cho tá»§ láº¡nh dáº¡ng danh sÃ¡ch/2.5D, tÃ¬m kiáº¿m, thÃªm/sá»­a kiá»ƒm kÃª, nháº¯c háº¡n vÃ  cÃ i Ä‘áº·t nháº¯c nhá»Ÿ báº±ng dá»¯ liá»‡u giáº£ láº­p; giá»¯ Ä‘Æ°á»ng biÃªn repository Ä‘á»ƒ thay báº±ng Serverpod sau.

**Architecture:** Flutter presentation dÃ¹ng controller dá»±a trÃªn `ChangeNotifier` cÃ³ sáºµn trong SDK vÃ  má»™t interface `FridgeRepository` báº¥t Ä‘á»“ng bá»™. Giai Ä‘oáº¡n UI dÃ¹ng `MockFridgeRepository` trong bá»™ nhá»›; widget khÃ´ng gá»i Serverpod client trá»±c tiáº¿p. API/model/migration/notification tháº­t thuá»™c giai Ä‘oáº¡n riÃªng sau khi contract Ä‘Æ°á»£c chá»‘t.

**Tech Stack:** Flutter/Dart theo `pubspec.yaml` hiá»‡n táº¡i, Material 3, `ChangeNotifier`, `CustomPainter`, `LongPressDraggable`/`DragTarget`; khÃ´ng thÃªm dependency cho state management, áº£nh 3D hoáº·c notification.

**Spec:** `docs/03.design/04.screen/APP-013-fridge-inventory-reminders.md`

## Global Constraints

- MÃ u chÃ­nh `#0E8B44`; bá» máº·t tráº¯ng/sÃ¡ng theo thiáº¿t káº¿ APP-013.
- Tá»§ láº¡nh cÃ³ Ä‘Ãºng hai mode thay tháº¿ nhau: Danh sÃ¡ch vÃ  Tá»§ 2.5D; search dropbar/query dÃ¹ng chung.
- Tá»§ 2.5D dÃ¹ng khoang tá»§ váº½ 2.5D vÃ  icon thá»±c pháº©m 2D; khÃ´ng dÃ¹ng 3D realtime.
- NgÆ°á»i dÃ¹ng chá»‰ chá»n thá»±c pháº©m tá»« danh má»¥c admin; khÃ´ng táº¡o/sá»­a tÃªn, áº£nh, category hoáº·c unit táº¡i flow kiá»ƒm kÃª.
- Form chá»‰ hiá»ƒn thá»‹ quantity khi catalog item cho phÃ©p; há»— trá»£ ngÃ y háº¿t háº¡n vÃ  note theo thiáº¿t káº¿.
- Báº£n UI khÃ´ng gá»i API, khÃ´ng sá»­a Serverpod model/endpoint/migration/client, khÃ´ng gá»­i notification vÃ  khÃ´ng thÃªm dependency.
- Mock data/settings/arrangement chá»‰ sá»‘ng trong bá»™ nhá»›; khÃ´ng táº¡o cáº£m giÃ¡c dá»¯ liá»‡u Ä‘Ã£ Ä‘Æ°á»£c lÆ°u Ä‘á»“ng bá»™ hoáº·c gá»­i thÃ´ng bÃ¡o tháº­t.
- Giá»¯ auth/client initialization hiá»‡n táº¡i theo root `AGENTS.md`; khÃ´ng sá»­a auth behavior nhÆ° má»™t pháº§n feature nÃ y.
- ChÆ°a dá»±ng Search/Profile screens ngoÃ i scope. Shell UI táº¡m cÃ³ hai Ä‘Ã­ch Tá»§ láº¡nh vÃ  Nháº¯c nhá»Ÿ; settings má»Ÿ tá»« icon trÃªn mÃ n Nháº¯c nhá»Ÿ.

---

## Báº£n Ä‘á»“ file

### Táº¡o

- `intelli_homemaker_flutter/lib/app/app_theme.dart` â€” color scheme, typography roles vÃ  component defaults.
- `intelli_homemaker_flutter/lib/app/app_shell.dart` â€” hai Ä‘Ã­ch navigation trong scope UI.
- `intelli_homemaker_flutter/lib/features/fridge/domain/fridge_zone.dart` â€” ngÄƒn tá»§.
- `intelli_homemaker_flutter/lib/features/fridge/domain/fridge_view_mode.dart` â€” danh sÃ¡ch/2.5D mode.
- `intelli_homemaker_flutter/lib/features/fridge/domain/food_catalog_item.dart` â€” read-only food metadata tá»« admin catalog.
- `intelli_homemaker_flutter/lib/features/fridge/domain/fridge_item.dart` â€” UI inventory item vÃ  2.5D placement.
- `intelli_homemaker_flutter/lib/features/fridge/domain/fridge_item_draft.dart` â€” fields cáº§n Ä‘á»ƒ thÃªm má»¥c, trÆ°á»›c khi cÃ³ server ID.
- `intelli_homemaker_flutter/lib/features/fridge/domain/reminder_preferences.dart` â€” preference state cho mÃ n settings.
- `intelli_homemaker_flutter/lib/features/fridge/data/fridge_repository.dart` â€” async UI data boundary.
- `intelli_homemaker_flutter/lib/features/fridge/data/mock_fridge_repository.dart` â€” fixture/local in-memory implementation.
- `intelli_homemaker_flutter/lib/features/fridge/application/fridge_controller.dart` â€” load, search, mode, CRUD preview, placement vÃ  reminder settings state.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/fridge_screen.dart` â€” APP-013 shell.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/reminders_screen.dart` â€” APP-014.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/reminder_settings_screen.dart` â€” APP-015.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_mode_switcher.dart` â€” mode segmented control.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_search_dropbar.dart` â€” shared expanding search.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_item_card.dart` â€” list/detail summary item.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/food_icon.dart` â€” reusable 2D icon/fallback.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_2_5d_view.dart` â€” layered cabinet viewport.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_cabinet_painter.dart` â€” cabinet, shelves and drawer surfaces.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_item_sprite.dart` â€” draggable/tappable 2D item.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/catalog_food_picker_sheet.dart` â€” select existing admin food.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_item_editor_sheet.dart` â€” add/edit allowed inventory fields.
- `intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/reminder_card.dart` â€” reminder row and status.

### Modify

- `intelli_homemaker_flutter/lib/main.dart` â€” apply theme and show feature shell after existing app initialization/auth gate.

### Explicitly untouched

- `intelli_homemaker_flutter/pubspec.yaml` and lockfiles â€” no new package required.
- `intelli_homemaker_flutter/lib/client.dart`, `intelli_homemaker_server/`, `intelli_homemaker_client/` â€” no real API work.
- Generated Serverpod files, schema, migrations, project CI, and test files.

## Interfaces for the UI-only stage

Define these types before connecting widgets so the mock and future Serverpod adapter share a stable presentation contract.

```dart
abstract interface class FridgeRepository {
  Future<List<FoodCatalogItem>> getCatalogFoods();
  Future<List<FridgeItem>> getFridgeItems();
  Future<bool> addFridgeItem(FridgeItemDraft draft);
  Future<void> updateFridgeItem(FridgeItem item);
  Future<ReminderPreferences> getReminderPreferences();
  Future<void> saveReminderPreferences(ReminderPreferences preferences);
}
```

`FoodCatalogItem` carries `String id`, `String name`, `String categoryName`, `String? unitName`, `bool tracksQuantity`, and `String iconKey`. It has no edit methods in this UI.

`FridgeItem` carries `String id`, `String foodId`, display snapshot (`name`, `iconKey`, `String? unitName`), `double? quantity`, `DateTime? expiryDate`, `String note`, `FridgeZone zone`, `double x`, `double y`, and `int zIndex`. Normalized `x`/`y` stay in `[0, 1]` within the selected zone. Placement fields are mock presentation state only until backend contract decides persistence.

`FridgeItemDraft` carries `String foodId`, `double? quantity`, `DateTime? expiryDate`, `String note`, `FridgeZone zone`, `double x`, `double y`, and `int zIndex`. Repository `addFridgeItem` returns `false` for a duplicate `foodId`, `true` when it inserted the fixture; a future Serverpod adapter maps duplicate API response to the same result.

`ReminderPreferences` carries `bool enabled`, `Set<int> leadTimesInDays`, `int reminderHour`, `int reminderMinute`, and a UI-level `bool notificationEnabled` preference. The mock must not call OS notification APIs or claim a notification was scheduled.

`FridgeViewMode` is `enum FridgeViewMode { list, cabinet }`. `FridgeController({required FridgeRepository repository}) extends ChangeNotifier` exposes read-only `List<FridgeItem> items`, `List<FoodCatalogItem> catalogFoods`, `ReminderPreferences preferences`, `FridgeViewMode selectedMode`, `String searchQuery`, `bool isLoading`, and `String? errorMessage`; commands are `Future<void> load()`, `void setMode(FridgeViewMode mode)`, `void setSearchQuery(String query)`, `Future<bool> addItem(FridgeItemDraft draft)`, `Future<void> updateItem(FridgeItem item)`, `void moveItem({required String itemId, required FridgeZone zone, required double x, required double y})`, and `Future<void> savePreferences(ReminderPreferences value)`.

---

## Tasks

### Task 1: Táº¡o domain model, repository boundary vÃ  mock controller

**Files:** create the four domain files, `fridge_repository.dart`, `mock_fridge_repository.dart`, and `fridge_controller.dart` listed above.

**Interface:** `AppShell({required FridgeRepository repository})` creates one controller in `initState`, calls `load()` once, passes it to both screens, and disposes it. Widgets receive `FridgeController`; they do not import `MockFridgeRepository` or Serverpod client.

- [ ] Táº¡o `FridgeZone` enum vá»›i `fresh`, `produce`, `freezer`; thÃªm label tiáº¿ng Viá»‡t vÃ  label accessible cho tá»«ng zone.
- [ ] Táº¡o `FridgeViewMode` enum vá»›i `list` vÃ  `cabinet`.
- [ ] Táº¡o immutable `FoodCatalogItem`, `FridgeItem`, `ReminderPreferences` models; nullable quantity/unit and expiry remain nullable.
- [ ] Táº¡o immutable `FridgeItemDraft` chá»©a `foodId`, optional quantity/expiry, note, zone vÃ  normalized placement; ID do repository tráº£ vá» khi add thÃ nh cÃ´ng.
- [ ] Táº¡o `FridgeRepository` async interface exactly as shown above.
- [ ] Táº¡o fixture catalog tá»« thá»±c pháº©m cÃ³ sáºµn trong áº£nh: sá»¯a, trá»©ng, cÃ  chua, rau cáº£i, cÃ  rá»‘t, Ä‘Ã¡ viÃªn, thá»‹t gÃ ; má»—i fixture cÃ³ unit/quantity applicability vÃ  `iconKey` rÃµ.
- [ ] Táº¡o inventory fixtures vá»›i má»™t sá»‘ item cÃ³ háº¡n hÃ´m nay, cÃ²n 2 ngÃ y, quÃ¡ háº¡n, vÃ  khÃ´ng cÃ³ háº¡n; Ä‘áº·t items á»Ÿ Ä‘á»§ ba zones.
- [ ] Implement mock add/update/move/preferences in memory; return `false` from add on repeated `foodId` and show a user-readable duplicate message in the add sheet.
- [ ] Implement controller load/error/loading state and derived reminder statuses using device-local calendar dates; no fake notification scheduling.
- [ ] Implement the exact typed `FridgeController` commands/getters listed in â€œInterfaces for the UI-only stageâ€; notify listeners after each successful state change.
- [ ] Giá»¯ `MockFridgeRepository` mutable only inside its repository; expose unmodifiable snapshots from controller.

**Deliverable:** screens can render all sample states and edit them during the current run; restart can reset data.

### Task 2: Ãp theme vÃ  dá»±ng shell tá»›i hai mÃ n trong scope

**Files:** create `app_theme.dart`, `app_shell.dart`; modify `main.dart`.

**Consumes:** `FridgeController`, existing `SignInScreen`, existing `initializeClient()`.

**Produces:** themed `MaterialApp` and `AppShell({required FridgeRepository repository})` with Fridge/Reminders selection.

- [ ] Define exact palette tokens from APP-013, including white/surface/background/outline/text/warning/danger colors.
- [ ] Configure Material 3 light theme, text styles, card/input/button defaults, 8 dp spacing conventions, and safe bottom inset.
- [ ] Create `AppShell` with `late final FridgeController _controller`; construct it once from the injected repository in `initState`, call `_controller.load()`, pass it to both destination screens, and call `_controller.dispose()` in `dispose`.
- [ ] Use two in-scope navigation destinations only; set Fridge as initial destination and Reminder as second. Settings remains pushed from Reminder settings icon.
- [ ] Update `main.dart` to preserve `WidgetsFlutterBinding` and `initializeClient()`; set `MaterialApp.home` to `SignInScreen(child: AppShell(repository: MockFridgeRepository()))`, preserving the existing Serverpod auth screen without invoking feature endpoints.
- [ ] Do not rename `MyApp` or alter Serverpod client/auth behavior beyond wiring the feature UI into the root.

**Deliverable:** feature opens from app root with consistent theme and can switch between Fridge and Reminders without recreating mock state.

### Task 3: Dá»±ng APP-013 list mode vÃ  search dropbar

**Files:** create `fridge_screen.dart`, `fridge_mode_switcher.dart`, `fridge_search_dropbar.dart`, `fridge_item_card.dart`, and `food_icon.dart`.

**Consumes:** controller `items`, `selectedMode`, `searchQuery`, `setMode`, `setSearchQuery`.

- [ ] Build APP-013 app bar, reminder-count badge, short inventory summary, mode switcher, search control, body, and Add CTA following the spec.
- [ ] Build list cards with 2D icon, food name, optional quantity+unit, expiry status/date, zone, and one-line note.
- [ ] Order list by expiry status/date then name; no total quantity aggregation across unlike units.
- [ ] Implement closed search bar and expanding dropbar with focus, clear, close, max-five suggestions, bounded result area, no-results state, and Add-from-catalog CTA.
- [ ] Search only current inventory from either mode. Preserve query when switching modes; in list mode filter and scroll to selected card.
- [ ] Build accessible selected/unselected states, minimum 48 dp touch areas, loading/error/empty states, and keyboard dismissal.
- [ ] Detail tap opens item summary; route Edit into the editor sheet from Task 5.

**Deliverable:** complete list experience and shared search behavior in a single screen; no custom food creation.

### Task 4: Dá»±ng cabinet 2.5D vÃ  arrangement gestures

**Files:** create `fridge_2_5d_view.dart`, `fridge_cabinet_painter.dart`, and `fridge_item_sprite.dart`; complete hooks in `fridge_screen.dart` and controller.

**Consumes:** zone geometry, item normalized placement, `moveItem`, search selection.

- [ ] Draw a light front-facing open fridge with shallow perspective side walls, shelves, produce drawer, freezer compartment, rounded cabinet frame, and soft shadows using `CustomPainter`.
- [ ] Lay out each zone using `LayoutBuilder`; convert normalized item `x`/`y` to local coordinates without storing screen pixels.
- [ ] Render food as flat 2D icon, short name chip, and optional quantity; keep overlapping icons/labels readable and clip to cabinet bounds.
- [ ] Implement `LongPressDraggable`/`DragTarget`; on zone change, update zone and normalized position, then raise `zIndex`. Invalid drop restores previous position.
- [ ] Prevent gesture conflict: quick tap opens item detail; long press begins drag after the 250 ms spec threshold.
- [ ] Provide non-drag action `Di chuyá»ƒn tá»›i ngÄƒnâ€¦` from detail sheet for accessibility and precision.
- [ ] Selecting search result in 2.5D mode scrolls/focuses the zone, highlights the item briefly, and does not rearrange it.
- [ ] Preserve arrangement across mode switches and current app session only; do not write local storage or server state in UI phase.

**Deliverable:** usable interactive 2.5D fridge composed of 2D food objects, with arrangement held in the mock controller.

### Task 5: Dá»±ng catalog picker vÃ  add/edit form

**Files:** create `catalog_food_picker_sheet.dart`, `fridge_item_editor_sheet.dart`; connect to `FridgeScreen` and controller.

**Consumes:** `catalogFoods`, item CRUD commands, `tracksQuantity`, catalog unit.

- [ ] Add CTA opens a picker containing only admin catalog fixtures, with catalog search, 2D icon, category, and unit.
- [ ] When food already exists in fridge, disable duplicate add and offer opening existing item for edit, matching current assignment API duplicate behavior.
- [ ] After selecting catalog food, open editor with only permitted fields: quantity when `tracksQuantity`, expiry date, note, and optional initial zone when launched in 2.5D.
- [ ] Keep name, image, category, and unit read-only; no â€œcreate new foodâ€ affordance.
- [ ] Use Material date picker and render `dd/MM/yyyy`; support clearing date only in fixture types configured as optional.
- [ ] Validate quantity as positive numeric input when shown; preserve unit from catalog. Keep note optional and multiline.
- [ ] Save through controller; show progress/validation/duplicate/failure feedback. On failure, retain entered values; on success, close sheet and refresh both modes.
- [ ] Edit sheet changes quantity/expiry/note only; move-to-zone stays a separate action on 2.5D items.

**Deliverable:** add/edit loop uses only catalog foods and permitted inventory fields.

### Task 6: Dá»±ng APP-014 reminder list vÃ  APP-015 settings

**Files:** create `reminders_screen.dart`, `reminder_settings_screen.dart`, `reminder_card.dart`; connect to controller and `AppShell`.

**Consumes:** fridge items, derived expiry status, reminder preferences, preference save command.

- [ ] Build APP-014 title, settings button, configured-lead-time summary, filters All/Soon/Today/Expired, grouped list, empty/error states, and permission-unavailable information state.
- [ ] Derive groups from the mock inventory and local date; sort earliest first; do not include items without expiry.
- [ ] Reminder card shows 2D icon, name, optional quantity, date, relative day count, note, and text+icon status.
- [ ] Card actions open the exact item in Fridge mode and open its edit sheet with current expiry value.
- [ ] Build APP-015 master switch, selectable lead times (1/3/7 days and due date), time picker, in-app/push preference rows, OS permission explanation, and save/offline feedback.
- [ ] Store settings in the mock repository/controller only. Do not add notification plugin, request OS permission, schedule a notification, or label a local toggle as synced.
- [ ] Master off disables reminder delivery preference controls but leaves the in-app Reminder destination accessible.
- [ ] Ensure back navigation returns to APP-014 and retains selected filter/scroll while the shell lives.

**Deliverable:** reminder list and settings work end to end in mock mode without any backend or OS notification side effect.

### Task 7: GhÃ©p luá»“ng vÃ  review UI báº±ng app preview

**Files:** only feature/app files created above; do not change tests or backend.

- [ ] Walk through: app root â†’ fridge/list â†’ search result â†’ edit â†’ switch to 2.5D â†’ drag item â†’ reminders â†’ edit expiry â†’ settings â†’ back.
- [ ] Review the design states: no inventory, no search match, catalog empty, duplicate catalog item, no expiry date, due today, soon, expired, loading/error, preference off, and notification permission unavailable.
- [ ] Review compact phone layout: keyboard/dropbar, long list scrolling, bottom navigation inset, sheets, 2.5D bounds, and text scaling.
- [ ] Review wide window/tablet layout: readable max-width, cabinet sizing, drag zones, and no stretched form fields.
- [ ] Confirm no user-visible state implies server save or notification delivery; reset/restart of app may reset mock data.
- [ ] Compare each screen against APP-013 spec and record visual decisions needed from user; do not implement API in this task.

**Deliverable:** all three designed surfaces are reachable and reviewable with local mock data.

## Later Phase â€” Serverpod API integration (separate plan)

Do not execute this phase as part of the UI-first work. Start a new technical plan after decisions in section 10 of the design file are resolved, especially:

1. Whether `useWithin` means an absolute expiry date or relative duration.
2. Quantity applicability source and whether one food may have multiple expiry lots.
3. Whether `storageZone`/`x`/`y`/`zIndex` are shared household data or device-local preferences.
4. Reminder lead-time ownership, timezone, delivery channel, and overdue repeat policy.

The later adapter should implement `FridgeRepository` using generated Serverpod client calls, preserving screen/controller contracts where possible. Server endpoints, protocol models, authorization, migrations, reminder scheduling, and generated client changes require their own reviewed API/data design; do not map the current REST fields blindly.

## Plan self-review

- Two modes, shared search, catalog-only add, conditional quantity, expiry/note, 2.5D drag, reminder list and settings each map to Tasks 1â€“7.
- API, migrations and notification delivery are isolated to a later phase.
- No new dependencies, test files or runtime configuration are in this plan.
- `FridgeRepository` method signatures are used consistently by the controller, mock, UI, and future adapter.
- Known contract gaps and design choices are carried forward explicitly instead of being guessed.
