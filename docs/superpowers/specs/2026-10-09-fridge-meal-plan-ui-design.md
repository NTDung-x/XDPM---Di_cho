# Dev-spec: Fridge và Meal Plan UI

**Ngày:** 2026-10-09  
**Trạng thái:** Draft để review  
**Phạm vi:** Hoàn thiện hai màn Fridge và Meal Plan theo Figma Make hiện hành, tái sử dụng chọn lọc component từ nhánh `origin/component`.  
**Nguồn thiết kế:** [Figma Make adaptation](../../03.design/04.screen/figma-make-adaptation.md), [APP-013](../../03.design/04.screen/APP-013-fridge-inventory-reminders.md), [05_fridge_list.png](../../03.design/assets/figma-adaptation/png/05_fridge_list.png), [12_meal_plan.png](../../03.design/assets/figma-adaptation/png/12_meal_plan.png), [13_dish_picker.png](../../03.design/assets/figma-adaptation/png/13_dish_picker.png).

## 1. Mục tiêu

Đưa giao diện Fridge hiện tại từ list/2.5D mode sang grid inventory theo Figma; hoàn thiện Meal Plan screen bằng các component có sẵn trong nhánh `component`; kết nối hai màn với app shell 5 tab đã chọn. Fridge và Meal Plan phải chạy với mock repository qua domain/controller, để UI không phụ thuộc trực tiếp vào mock model của component branch.

## 2. Quyết định thiết kế

1. **Shell:** dùng năm tab Home, Tasks, Fridge, Plan, Settings như prototype. Trong phạm vi này chỉ Fridge và Plan hoạt động; Home, Tasks, Settings là placeholder. Reminders tiếp tục là màn con truy cập từ Fridge và dùng chung `FridgeController`; Reminder Settings mở từ Reminders.
2. **Tích hợp component:** tái dùng ý tưởng/giao diện các component lọc Fridge, food card, date calendar, meal section, dish card và dish picker từ `origin/component`. Không merge nguyên branch; loại `MainLayout` placeholder khỏi phần lắp ghép cuối và thay `Food`/`Dish` mock model bằng model thuộc feature.
3. **Fridge:** chỉ dùng grid hai cột, search, category filter, add-from-catalog, item detail và edit flow. Không thêm delete action vì repository/API hiện tại chưa có delete contract. Bỏ 2.5D view, mode switch, drag/drop, placement state và mọi điều hướng/acceptance liên quan đến layout 2.5D.
4. **Catalog ownership:** Fridge chỉ thêm food có sẵn trong catalog. Không cho tạo tên/category/unit/catalog item mới từ form inventory. Food metadata (tên, category, đơn vị, icon/ảnh) do catalog cung cấp; chỉ field inventory được phép mới sửa.
5. **Meal Plan:** hiển thị ngày được chọn, tuần/ngày lân cận, các khu vực Breakfast/Lunch/Dinner, danh sách món trong từng bữa, thao tác thêm món bằng bottom sheet và xóa món khỏi plan. Picker đánh dấu món đã có và món gợi ý theo meal type, theo behavior nhìn thấy ở component hiện hành.
6. **Data stage:** dùng mock repositories; không thêm Serverpod endpoint, protocol model, migration, notification scheduling, recipe CRUD hoặc grocery generation trong slice này. Không suy diễn API bài tập lớn thành Serverpod contract.
7. **Theme:** dùng theme tokens hiện có trong `lib/shared/` và design reference: brand `#16A34A`, canvas `#F5F8F4`, ink `#10281A`, muted `#6B7F73`, line `#E6ECE7`, danger `#E5484D`; font Plus Jakarta Sans cho body và Bricolage Grotesque cho heading nếu asset/theme đã được cấu hình.

## 3. Tác động lên code hiện tại

### Fridge

- `FridgeScreen` hiện vẫn nối `FridgeModeSwitcher`, `FridgeViewMode`, `FridgeCabinetView` và list card. Thiết kế mới chuyển screen sang grid/filter theo Figma.
- `FridgeController` hiện giữ `selectedMode`, search và dữ liệu item/catalog/reminder. Loại mode state/commands và lệnh di chuyển vị trí sau khi xác minh không còn caller.
- `FridgeItem` hiện có `zone`, `x`, `y`, `zIndex` phục vụ layout 2.5D. Gỡ các field này khỏi UI-domain mock model nếu không được API/schema hay feature khác dùng; không thay đổi Serverpod API/schema trong phạm vi này.
- `FridgeRepository` và mock repository tiếp tục làm data boundary. Chỉ mở rộng contract cho delete hoặc category filtering nếu implementation hiện có chưa cung cấp khả năng cần thiết; không tạo repository UI phụ.
- Dùng category từ `FoodCatalogItem.categoryName` để filter; giữ search và filter tách state, giữ filter khi query hoặc tab thay đổi theo hành vi đã mô tả trong APP-013.
- Thẻ grid hiển thị tên, quantity/unit khi catalog hỗ trợ, trạng thái expiry dạng chữ kèm màu. Search/filter không có kết quả phải phân biệt với inventory rỗng.

### Meal Plan

- Tạo feature riêng dưới `lib/features/meal_plan/` theo pattern domain/data/application/presentation đang dùng trong `features/fridge/`.
- Chuyển `MealPlanCalendar`, `MealAreaSection`, `DishCard` và `AddDishForm` thành component presentation của feature; component nhận model/typed callback, không import mock model branch hoặc truy cập repository.
- Meal plan domain phải mô tả ngày, meal type và dish metadata cần render. Mock repository cung cấp kế hoạch theo ngày và dish catalog. Controller giữ selected date, plan đã tải, loading/error và command add/remove.
- Không thêm recipe details, recipe editor, ingredient scaling hoặc meal-to-shopping-list behavior.

### App shell

- Thay shell hai tab hiện tại bằng `IndexedStack` năm destination và `NavigationBar` theo prototype; index 2 là Fridge, index 3 là Meal Plan.
- Dùng cùng controller instance cho Fridge/Reminders; khởi tạo controller Meal Plan riêng qua repository injection. Chọn tab giữ state màn.
- Home, Tasks, Settings là placeholder có nhãn rõ; không giả vờ là feature hoàn thiện. Không sửa luồng đăng nhập/bootstrap ngoài thay đổi `home` cần để mở shell hiện hành.

## 4. Hành vi và trạng thái bắt buộc

### Fridge — APP-013

- **Loading:** skeleton/indicator cho grid; filter và search controls vẫn ở vị trí ổn định.
- **Inventory rỗng:** nội dung empty state theo visual reference, CTA mở catalog.
- **Không có kết quả:** thông báo riêng, nút clear query/filter.
- **Load/save lỗi:** hiển thị lỗi và Retry phù hợp; save lỗi giữ dữ liệu form.
- **Category/search:** category filter chỉ lọc inventory; catalog chỉ tìm trong add flow. Query không bị mất khi chỉ đổi category.
- **Add:** chọn catalog food → nhập field inventory hợp lệ → save thành công mới đóng sheet/cập nhật grid. Duplicate tuân theo repository/API behavior hiện có; không tạo duplicate ngầm.
- **Detail/edit:** mở chi tiết và edit theo flow hiện hành. Không expose delete action khi chưa có repository/API contract.
- **Expiry:** status có text rõ cho expired/today/soon/fresh; màu là tín hiệu phụ. Ngưỡng giữ theo logic APP-013 hiện có đến khi có requirement khác.

### Meal Plan — APP-025

- **Date selection:** dải ngày hiện tại và điều hướng tháng/ngày theo asset. Chọn ngày tải lại meals ngày đó và cập nhật heading.
- **Meal sections:** Breakfast, Lunch, Dinner; mỗi section có danh sách món hoặc empty action mở picker.
- **Add dish:** picker lọc/gợi ý món theo meal type, hiển thị món đã được thêm cho ngày/bữa hiện tại, không cho thêm cùng dish hai lần vào cùng một meal slot.
- **Remove dish:** cập nhật plan theo kết quả repository; lỗi phải giữ món trong UI và báo lỗi.
- **Loading/error/empty:** hiển thị theo ngày đang xem; retry giữ selected date.
- **Persistence scope:** state sống trong mock repository hiện tại; không cam kết lưu qua lần chạy app hoặc đồng bộ người dùng.

### Shell

- Chọn Fridge/Plan/Reminder và quay lại giữ state search/date đã có.
- Settings/Profile action ngoài thiết kế hoạt động không được thêm behavior giả; placeholder giữ tên tab.
- Safe area, scroll dưới navigation, keyboard inset cho search/form, touch target tối thiểu 48 dp và semantics cho control.

## 5. Hợp đồng, dữ liệu, bảo mật và API

- **API:** không thêm hoặc đổi `API-XXX`. API inventory/expiry/reminder và Meal Plan Serverpod chưa được đặc tả; UI tiếp tục qua mock repository.
- **Model/schema:** không có thay đổi Serverpod model, generated client hoặc DB. Xóa `zone/x/y/zIndex` chỉ ở frontend UI-domain mock nếu tìm kiếm toàn repo xác nhận các field chỉ phục vụ cabinet renderer.
- **Authorization:** không phát sinh ranh giới quyền mới vì chưa nối dữ liệu server. Khi thêm adapter thật sau này, server phải kiểm tra owner/household và quyền truy cập; client không tự quyết quyền.
- **Privacy:** không thêm telemetry hay log payload cá nhân. Mock data phải là dữ liệu giả.
- **Errors:** repository exceptions được chuyển thành message có thể retry; không hiển thị raw exception hoặc báo saved trước khi thao tác thành công.

## 6. Acceptance criteria

- **AC-FR-01:** App mở shell 5 tab; Fridge và Plan truy cập được, Home/Tasks/Settings hiện placeholder.
- **AC-FR-02:** Fridge hiển thị inventory dạng grid hai cột theo design; không còn mode switch hoặc UI 2.5D.
- **AC-FR-03:** Người dùng tìm kiếm và lọc theo category; empty inventory khác no-result state; clear filter/query khôi phục inventory.
- **AC-FR-04:** Người dùng thêm item từ catalog qua form inventory; không thể tạo food catalog mới trong flow này; lỗi save giữ draft.
- **AC-FR-05:** Item card hiển thị tên, quantity/unit khi có, expiry label có chữ; item có thể mở detail/edit flow hiện hành.
- **AC-FR-06:** Reminders và Reminder Settings vẫn hoạt động qua đường dẫn từ Fridge, dùng chung fridge state.
- **AC-MP-01:** Meal Plan hiển thị ngày chọn được, tháng/date controls, ba meal sections và trạng thái empty/loading/error.
- **AC-MP-02:** Người dùng đổi ngày và thấy plan tương ứng; retry không đổi selected date.
- **AC-MP-03:** Người dùng thêm dish qua picker vào đúng ngày/bữa, thấy added/suggested status và không thêm trùng cùng một bữa.
- **AC-MP-04:** Người dùng xóa dish khỏi plan; khi repository lỗi, UI giữ item và báo lỗi.
- **AC-SH-01:** Chuyển tab không tái tạo state của Fridge hoặc Meal Plan; Reminder quay về đúng tab/màn liên quan.
- **AC-A11Y-01:** Mọi control thao tác chính có semantics/label; target tối thiểu 48 dp; nội dung có thể scroll ở viewport 390×844 logical px và với bàn phím mở.

## 7. Verification scope

Theo coding convention, implementation plan sẽ nêu kiểm thử tại Flutter package cho filter/search, grid/empty/error, add/edit flow, date selection, add/remove plan và shell navigation. Lệnh dự kiến sau implementation: `flutter analyze` và `flutter test` trong `intelli_homemaker_flutter/`. Chưa chạy kiểm tra vì đây là dev-spec, chưa có thay đổi code.

## 8. Traceability

| Screen/flow | Component/source | Requirement/design | API/data | Acceptance |
|---|---|---|---|---|
| APP-013 Fridge grid | `origin/component`: `fridge_filter_bar.dart`, `fridge_food_card.dart`; current `FridgeScreen`, catalog picker/editor | APP-013; FLOW-013; Figma `05_fridge_list.png` | Existing mock `FridgeRepository`; no API/DB change | AC-FR-02…05, AC-A11Y-01 |
| APP-014 Reminders | Existing `RemindersScreen` | APP-013; FLOW-014; Figma `10_reminders.png` | Existing mock fridge/reminder preference data | AC-FR-06 |
| APP-015 Reminder Settings | Existing `ReminderSettingsScreen` | APP-013; Figma `11_reminder_settings.png` | Existing mock preferences; OS notification integration out of scope | AC-FR-06 |
| APP-025 Meal Plan | `origin/component`: `meal_plan_calendar.dart`, `meal_plan_section.dart`, `meal_plan_dish_card.dart`, `meal_plan_add_form.dart` | Figma `12_meal_plan.png`; FLOW-019 | New feature mock repository only; no API/DB change | AC-MP-01…04, AC-A11Y-01 |
| App shell | `origin/component` layout concept; current `AppShell` | Figma 5-tab navigation | No API/data changes | AC-FR-01, AC-SH-01 |

## 9. Open questions / assumptions for later product decision

1. Meal plan timezone and day boundary are not defined. UI mock uses device-local dates; server contract must decide this before persistence.
2. Design shows a single day view and three meal types; recurrence, servings, planning across households and concurrent edits remain out of scope.
3. Exact locale/copy is not settled across current Vietnamese UI and English Figma labels. First implementation should preserve project Vietnamese UI labels while matching Figma layout unless product explicitly requests English.
4. Existing contract does not clearly define inventory delete semantics or absolute expiry date vs `useWithin`. Do not expand API or claim durable deletion/expiry behavior in this UI slice.
5. Existing two-tab shell and Figma five-tab shell conflict; this spec records the approved choice: five tabs with three placeholders during this slice.

## 10. Explicitly out of scope

Home dashboard, Tasks, Settings/Family, Recipes list/detail/editor, shopping list generation, server endpoints, schema/migrations, notification scheduling/OS permission, authentication flow changes, image upload, real backend persistence, and all 2.5D cabinet visuals/drag-and-drop.
