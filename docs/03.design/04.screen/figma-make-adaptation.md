# Thiáº¿t káº¿ chuyá»ƒn Ä‘á»•i Figma Make cho Intelli Homemaker

**NgÃ y:** 2026-10-08
**Tráº¡ng thÃ¡i:** Bá»™ PNG tham chiáº¿u Ä‘Ã£ dá»±ng; concept ngoÃ i chá»©c nÄƒng hiá»‡n táº¡i chÆ°a pháº£i requirement
**Nguá»“n:** [Smart Grocery & Meal Planner â€” Figma Make](https://www.figma.com/make/rjuhcgfZFdD69rDFKrHVkV/Smart-Grocery---Meal-Planner--Community-)
**Bá»™ áº£nh:** [assets/figma-adaptation](../assets/figma-adaptation/README.md)

> áº¢nh giá»¯ tiáº¿ng Anh, tÃªn vÃ  dá»¯ liá»‡u demo theo prototype. MÃ n concept dÃ¹ng cÃ¹ng theme. ChÃºng lÃ  tÃ i liá»‡u thiáº¿t káº¿, khÃ´ng tá»± phÃª duyá»‡t product scope, route, API, permission hoáº·c business rule.

## 1. Pháº¡m vi vÃ  hÆ°á»›ng hÃ¬nh áº£nh

- TÃ¡ch tá»«ng screen/state cáº§n review thÃ nh PNG 390Ã—844 logical px, xuáº¥t 3Ã— (1170Ã—2532 px).
- BÃ¡m ná»™i dung, hierarchy, navigation, mÃ u, font, card, áº£nh mÃ³n Äƒn vÃ  tráº¡ng thÃ¡i nhÃ¬n tháº¥y trong Figma Make.
- **Bá» Tá»§ láº¡nh 2.5D.** APP-013 chá»‰ dÃ¹ng grid danh sÃ¡ch thá»±c pháº©m nhÆ° prototype.
- Gá»“m screen Ä‘ang cÃ³ trong app, screen module hiá»‡n cÃ³ trong Figma, vÃ  cÃ¡c concept bá»• sung theo module Figma cÃ²n thiáº¿u.
- KhÃ´ng sá»­a Flutter, Serverpod, API, database hoáº·c dependency.

| Token | GiÃ¡ trá»‹ | CÃ¡ch dÃ¹ng |
|---|---|---|
| Brand green | `#16A34A` | Primary action, active state, hero |
| Green light | `#22C55E` | Accent, illustration |
| Green deep | `#15803D` | Text/outline nháº¥n |
| Canvas | `#F5F8F4` | Ná»n app |
| Ink | `#10281A` | Text chÃ­nh |
| Muted | `#6B7F73` | Metadata, hint |
| Line | `#E6ECE7` | Viá»n, separator |
| Danger | `#E5484D` | Háº¡n gáº§n/validation |

- Body: Plus Jakarta Sans. Heading: Bricolage Grotesque.
- Card tráº¯ng, radius lá»›n; pill filter vÃ  expiry; 5-item navigation theo prototype: Home, Tasks, Fridge, Plan, Settings.
- MÃ n bá»• sung dÃ¹ng cÃ¹ng lÆ°á»›i, font, palette vÃ  icon line. áº¢nh mÃ³n Äƒn lÃ  asset há»— trá»£ theo prototype.
- Bá»‘ cá»¥c áº£nh lÃ  screen study cho review, khÃ´ng pháº£i screenshot byte-for-byte tá»« trang Figma.

## 2. Screen catalog

### Screen tá»« app hiá»‡n táº¡i hoáº·c nghiá»‡p vá»¥ Ä‘Ã£ cÃ³

| ID | Screen | Asset | Ghi chÃº |
|---|---|---|---|
| APP-013 | My Fridge â€” danh sÃ¡ch/grid | [05_fridge_list.png](../assets/figma-adaptation/png/05_fridge_list.png) | Grid phÃ¢n loáº¡i nhÆ° Figma; khÃ´ng cÃ²n mode 2.5D |
| APP-014 | Reminders | [10_reminders.png](../assets/figma-adaptation/png/10_reminders.png) | MÃ n nháº¯c háº¡n hiá»‡n cÃ³, Ã¡p dá»¥ng theme Figma |
| APP-015 | Reminder Settings | [11_reminder_settings.png](../assets/figma-adaptation/png/11_reminder_settings.png) | Concept hÃ¬nh áº£nh cho cÃ i Ä‘áº·t nháº¯c háº¡n hiá»‡n cÃ³ |
| APP-016 | Log in | [01_sign_in.png](../assets/figma-adaptation/png/01_sign_in.png) | Header vÃ  form theo prototype |
| APP-017 | Choose Food | [07_food_catalog.png](../assets/figma-adaptation/png/07_food_catalog.png) | Chá»n tá»« danh má»¥c |
| APP-018 | Add Food | [08_add_food.png](../assets/figma-adaptation/png/08_add_food.png) | Form thÃªm |
| APP-018 | Edit Food | [08_edit_food.png](../assets/figma-adaptation/png/08_edit_food.png) | Form sá»­a |
| APP-019 | Food details | [09_food_detail.png](../assets/figma-adaptation/png/09_food_detail.png) | Chi tiáº¿t inventory |

### Screen module Figma vÃ  concept má»Ÿ rá»™ng

| ID | Screen | Asset | PhÃ¢n loáº¡i |
|---|---|---|---|
| APP-020 | Create account | [22_register.png](../assets/figma-adaptation/png/22_register.png) | Concept auth |
| APP-021 | Reset password | [23_forgot_password.png](../assets/figma-adaptation/png/23_forgot_password.png) | Concept auth |
| APP-022 | Home dashboard | [02_home_dashboard.png](../assets/figma-adaptation/png/02_home_dashboard.png) | Placeholder tab trong shell 5 tab hiá»‡n táº¡i |
| APP-023 | Tasks | [03_tasks.png](../assets/figma-adaptation/png/03_tasks.png) | Placeholder tab trong shell 5 tab hiá»‡n táº¡i |
| APP-024 | Add Task | [04_task_editor.png](../assets/figma-adaptation/png/04_task_editor.png) | Figma flow/modal |
| APP-025 | Meal Plan | [12_meal_plan.png](../assets/figma-adaptation/png/12_meal_plan.png) | In-scope UI (Mock repository in-memory, tab Plan index 3) |
| APP-025 | Select dish | [13_dish_picker.png](../assets/figma-adaptation/png/13_dish_picker.png) | In-scope UI flow (Dish picker bottom sheet) |
| APP-026 | Recipes | [14_recipes.png](../assets/figma-adaptation/png/14_recipes.png) | Figma screen (Out of scope) |
| APP-027 | Recipe details | [15_recipe_detail.png](../assets/figma-adaptation/png/15_recipe_detail.png) | Figma flow |
| APP-028 | Shopping List | [17_grocery_list.png](../assets/figma-adaptation/png/17_grocery_list.png) | Concept bá»• sung theo grocery module |
| APP-028 | Shopping List empty | [18_grocery_empty.png](../assets/figma-adaptation/png/18_grocery_empty.png) | Empty state |
| APP-029 | Overview & Family | [19_family_settings.png](../assets/figma-adaptation/png/19_family_settings.png) | Placeholder tab trong shell 5 tab (Settings index 4) |
| APP-030 | Add Family Member | [20_invite_member.png](../assets/figma-adaptation/png/20_invite_member.png) | Figma flow/modal |
| APP-031 | Member settings | [21_member_settings.png](../assets/figma-adaptation/png/21_member_settings.png) | Concept bá»• sung |
| APP-032 | Add Recipe | [16_recipe_editor.png](../assets/figma-adaptation/png/16_recipe_editor.png) | Figma flow/modal |
| APP-033 | My Fridge empty | [06_fridge_empty.png](../assets/figma-adaptation/png/06_fridge_empty.png) | Empty state bá»• sung |

## 3. Navigation vÃ  flows

- Navigation chÃ­nh thá»©c Ä‘Æ°á»£c duyá»‡t: Shell 5 tab (Home, Tasks, Fridge, Plan, Settings).
  - Tab 0 (Home): Placeholder cÃ³ nhÃ£n rÃµ rÃ ng.
  - Tab 1 (Tasks): Placeholder cÃ³ nhÃ£n rÃµ rÃ ng.
  - Tab 2 (Fridge): MÃ n hÃ¬nh APP-013 Grid inventory hoÃ n chá»‰nh; Reminders (APP-014) truy cáº­p qua action icon trÃªn App Bar vÃ  chia sáº» cÃ¹ng `FridgeController`.
  - Tab 3 (Plan): MÃ n hÃ¬nh APP-025 Meal Plan hoÃ n chá»‰nh, káº¿t ná»‘i mock repository in-memory.
  - Tab 4 (Settings): Placeholder cÃ³ nhÃ£n rÃµ rÃ ng; Reminder Settings (APP-015) tiáº¿p tá»¥c má»Ÿ tá»« APP-014.
- Home liÃªn káº¿t Tasks, Fridge, Plan qua summary, â€œUse it upâ€ vÃ  bá»¯a hÃ´m nay (concept).
- Tasks: Family Group/Personal â†’ TO BUY/DONE â†’ Add Task.
- Fridge: category filter/search â†’ item detail; Add Food â†’ food catalog/editor.
- Plan: ngÃ y trong tuáº§n â†’ Breakfast/Lunch/Dinner â†’ Select dish (bottom sheet picker) â†’ thÃªm/xÃ³a mÃ³n.
- Settings: family members, profile, Meals & Recipes â†’ Add Family Member, member settings, Recipes, Recipe editor, Reminder settings.
- Shopping List bá»• sung Ä‘iá»u hÆ°á»›ng theo má»¥c tiÃªu project sau nÃ y.

## 4. HÃ nh vi/state cáº§n thiáº¿t khi triá»ƒn khai

- List: loading skeleton; empty cÃ³ CTA phÃ¹ há»£p; lá»—i táº£i cÃ³ Retry vÃ  giá»¯ filter.
- Form: field validation cáº¡nh trÆ°á»ng; lá»—i save giá»¯ ná»™i dung; state thÃ nh cÃ´ng chá»‰ hiá»ƒn thá»‹ sau káº¿t quáº£ lÆ°u.
- Fridge/reminder: expiry state luÃ´n cÃ³ chá»¯ vÃ  mÃ u; quyá»n notification OS tá»« chá»‘i khÃ´ng Ä‘Æ°á»£c giáº£ bÃ¡o Ä‘ang báº­t.
- Tasks: completion vÃ  assignment chá»‰ triá»ƒn khai sau khi chá»‘t semantics, quyá»n vÃ  household boundary.
- Plan/recipe/grocery: thÃªm mÃ³n/list chá»‰ cÃ³ effect sau save; khÃ´ng giáº£ Ä‘á»‹nh tá»± sinh grocery list hay chuáº©n hÃ³a nguyÃªn liá»‡u.
- Family: role, invite vÃ  thay Ä‘á»•i member cáº§n authorization tá»« server; mockup khÃ´ng lÃ  permission contract.
- Touch target má»¥c tiÃªu â‰¥48 dp; semantics cho control; contrast body má»¥c tiÃªu â‰¥4.5:1; há»— trá»£ safe area, bÃ n phÃ­m vÃ  text scaling.

## 5. CÃ¢u há»i má»Ÿ trÆ°á»›c implementation

1. CÃ¡c module Home/Tasks/Recipes/Grocery/Family cÃ³ Ä‘Æ°á»£c Ä‘Æ°a vÃ o product scope khÃ´ng? Æ¯u tiÃªn nÃ o?
2. App shell: ÄÃ£ chá»‘t lá»±a chá»n 5 tab theo Figma (Home, Tasks, Fridge, Plan, Settings) vá»›i Fridge (tab 2) vÃ  Plan (tab 3) hoÃ n thiá»‡n; Home, Tasks, Settings lÃ  placeholder cho slice hiá»‡n táº¡i. Reminders má»Ÿ tá»« Fridge.
3. Shopping List lÃ  module riÃªng hay má»Ÿ tá»« Home/Plan?
4. Recipe catalog, serving scaling, ingredient normalization vÃ  grocery auto-generation hoáº¡t Ä‘á»™ng tháº¿ nÃ o?
5. Task permission, recurrence, reminder, assignment vÃ  completion semantics lÃ  gÃ¬?
6. Family role, invite expiry/revoke, permission vÃ  rá»i/chuyá»ƒn household ra sao?
7. Serverpod Auth hiá»‡n há»— trá»£ register/recovery tháº¿ nÃ o?
8. Chá»‘t contract inventory, expiry vÃ  notification trÆ°á»›c khi ná»‘i API.

## 6. Traceability

- [User flows](../02.user-flow/figma-make-adaptation.md)
- [Screen/function/API matrix](../../06.traceability/screen_function_api_matrix.md)
- [Asset catalog, fonts, photos vÃ  lá»‡nh render](../assets/figma-adaptation/README.md)
- [APP-013 source of truth](APP-013-fridge-inventory-reminders.md)
