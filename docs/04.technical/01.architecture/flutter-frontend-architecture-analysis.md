# TÃ i liá»‡u PhÃ¢n tÃ­ch Kiáº¿n trÃºc Frontend Flutter (Intelli Homemaker)

- **MÃ£ tÃ i liá»‡u:** `ARCH-FE-001`
- **PhiÃªn báº£n:** `1.0.0`
- **NgÃ y cáº­p nháº­t:** `02/10/2026`
- **Tráº¡ng thÃ¡i:** `ÄÃ£ phÃª duyá»‡t / Ãp dá»¥ng thá»±c táº¿`
- **TÃ¡c giáº£ / NhÃ³m:** `Antigravity Pair Programming & Dev Team`
- **TÃ i liá»‡u quy chuáº©n liÃªn quan:**
  - Quy Æ°á»›c mÃ£ nguá»“n: [`docs/04.technical/00.convention/flutter-serverpod-coding-conventions.md`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/docs/04.technical/00.convention/flutter-serverpod-coding-conventions.md)
  - HÆ°á»›ng dáº«n tá»•ng thá»ƒ monorepo: [`AGENTS.md`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/AGENTS.md)
  - Äáº·c táº£ thiáº¿t káº¿ mÃ n hÃ¬nh tá»§ láº¡nh: [`docs/03.design/04.screen/APP-013-fridge-inventory-reminders.md`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/docs/03.design/04.screen/APP-013-fridge-inventory-reminders.md)

---

## 1. Giá»›i thiá»‡u & Bá»‘i cáº£nh dá»± Ã¡n

Dá»± Ã¡n **Intelli Homemaker** lÃ  má»™t giáº£i phÃ¡p quáº£n lÃ½ gia Ä‘Ã¬nh thÃ´ng minh Ä‘a ná»n táº£ng, gá»“m:
- **`intelli_homemaker_flutter`**: á»¨ng dá»¥ng di Ä‘á»™ng / web Ä‘a chá»©c nÄƒng (Frontend).
- **`intelli_homemaker_server`**: MÃ¡y chá»§ backend viáº¿t báº±ng Dart trÃªn ná»n táº£ng Serverpod.
- **`intelli_homemaker_client`**: Bá»™ SDK giao tiáº¿p máº¡ng do Serverpod tá»± Ä‘á»™ng sinh ra (Generated Code).

Frontend cá»§a dá»± Ã¡n Ä‘Ã²i há»i xá»­ lÃ½ nhiá»u tÆ°Æ¡ng tÃ¡c trá»±c quan (nhÆ° lÆ°á»›i kiá»ƒm kÃª tá»§ láº¡nh 2 cá»™t theo Figma Make, lá»c danh má»¥c vÃ  tÃ¬m kiáº¿m tá»©c thá»i, quáº£n lÃ½ káº¿ hoáº¡ch bá»¯a Äƒn Meal Plan theo ngÃ y/bá»¯a, Ä‘á»“ng bá»™ danh má»¥c chuáº©n vÃ  nháº¯c nhá»Ÿ thá»i háº¡n). Thiáº¿t káº¿ ban Ä‘áº§u cÃ³ thá»­ nghiá»‡m mÃ´ hÃ¬nh 2.5D cabinet/drag-drop nhÆ°ng Ä‘Ã£ chÃ­nh thá»©c bá»‹ bÃ£i bá» Ä‘á»ƒ chuyá»ƒn sang Grid 2 cá»™t tinh gá»n. Viá»‡c lá»±a chá»n má»™t kiáº¿n trÃºc rÃµ rÃ ng, cÃ³ tÃ­nh Ä‘á»™c láº­p cao vÃ  dá»… má»Ÿ rá»™ng lÃ  yáº¿u tá»‘ then chá»‘t giÃºp dá»± Ã¡n thÃ nh cÃ´ng.

---

## 2. MÃ´ hÃ¬nh Kiáº¿n trÃºc: Feature-First Clean Architecture

Dá»± Ã¡n Ã¡p dá»¥ng mÃ´ hÃ¬nh **Feature-First Clean Architecture** káº¿t há»£p nguyÃªn lÃ½ quáº£n lÃ½ tráº¡ng thÃ¡i pháº£n á»©ng (Reactive State Management). Thay vÃ¬ gom code theo loáº¡i file truyá»n thá»‘ng (`/models`, `/views`, `/controllers` á»Ÿ táº§ng root), mÃ£ nguá»“n Ä‘Æ°á»£c tá»• chá»©c thÃ nh cÃ¡c **TÃ­nh nÄƒng Ä‘á»™c láº­p (Features)**.

### SÆ¡ Ä‘á»“ cáº¥u trÃºc thÆ° má»¥c

```
intelli_homemaker_flutter/lib/
â”œâ”€â”€ app/
â”‚   â”œâ”€â”€ app_shell.dart              # Khung Ä‘iá»u hÆ°á»›ng chÃ­nh (5-destination NavigationBar: Home, Tasks, Fridge, Plan, Settings)
â”‚   â””â”€â”€ app_theme.dart              # Re-export cáº¥u hÃ¬nh theme cho toÃ n á»©ng dá»¥ng
â”œâ”€â”€ shared/                         # ThÆ° viá»‡n dÃ¹ng chung toÃ n bá»™ dá»± Ã¡n
â”‚   â”œâ”€â”€ shared.dart                 # Barrel file export
â”‚   â”œâ”€â”€ theme/
â”‚   â”‚   â”œâ”€â”€ app_colors.dart         # Báº£ng mÃ u ngá»¯ nghÄ©a (Primary, Surface, Alert...)
â”‚   â”‚   â””â”€â”€ app_theme.dart          # Cáº¥u hÃ¬nh Material 3 ThemeData chuáº©n hÃ³a
â”‚   â””â”€â”€ widgets/
â”‚       â”œâ”€â”€ app_button.dart         # Reusable Button (Elevated, Outlined, Stepper +/-)
â”‚       â”œâ”€â”€ app_badge.dart          # Reusable Status Badge (Safe, Soon, Danger)
â”‚       â”œâ”€â”€ empty_state_view.dart   # Reusable Empty State Placeholder
â”‚       â””â”€â”€ section_header.dart     # Reusable Section Title vá»›i váº¡ch chá»‰ thá»‹ mÃ u
â””â”€â”€ features/
    â”œâ”€â”€ fridge/                     # Feature Kho thá»±c pháº©m & Nháº¯c nhá»Ÿ (Grid 2 cá»™t)
    â”‚   â”œâ”€â”€ domain/                 # Layer 1: Thá»±c thá»ƒ nghiá»‡p vá»¥ thuáº§n tÃºy (FridgeItem, FoodCatalogItem, ReminderPreferences)
    â”‚   â”œâ”€â”€ data/                   # Layer 2: Há»£p Ä‘á»“ng dá»¯ liá»‡u & Repository (FridgeRepository, MockFridgeRepository)
    â”‚   â”œâ”€â”€ application/            # Layer 3: Quáº£n lÃ½ State & Äiá»u phá»‘i Use Cases (FridgeController)
    â”‚   â””â”€â”€ presentation/           # Layer 4: MÃ n hÃ¬nh & Giao diá»‡n Widget (FridgeScreen, RemindersScreen, EditorSheet)
    â””â”€â”€ meal_plan/                  # Feature Láº­p káº¿ hoáº¡ch bá»¯a Äƒn (Meal Plan)
        â”œâ”€â”€ domain/                 # Layer 1: Thá»±c thá»ƒ nghiá»‡p vá»¥ (MealType, MealDish, PlannedMeal)
        â”œâ”€â”€ data/                   # Layer 2: Há»£p Ä‘á»“ng dá»¯ liá»‡u & Repository (MealPlanRepository, MockMealPlanRepository)
        â”œâ”€â”€ application/            # Layer 3: Quáº£n lÃ½ State & Äiá»u phá»‘i Use Cases (MealPlanController)
        â””â”€â”€ presentation/           # Layer 4: MÃ n hÃ¬nh & Giao diá»‡n Widget (MealPlanScreen, Calendar, Section, DishCard, AddForm)
```

---

## 3. Chi tiáº¿t 4 Táº§ng trong má»—i Feature

```mermaid
flowchart TD
    subgraph Presentation_Layer ["Presentation Layer (lib/features/.../presentation)"]
        Screen["FridgeScreen / RemindersScreen"]
        Widgets["ItemCard / Cabinet2.5D / Dropbar"]
    end

    subgraph Application_Layer ["Application Layer (lib/features/.../application)"]
        Controller["FridgeController (ChangeNotifier)"]
        State["Loading, SearchQuery, FilteredItems, ViewMode"]
    end

    subgraph Domain_Layer ["Domain Layer (lib/features/.../domain)"]
        Entities["FridgeItem / FoodCatalogItem / ReminderPreferences"]
        Enums["FridgeZone / FridgeViewMode"]
    end

    subgraph Data_Layer ["Data Layer (lib/features/.../data)"]
        Interface["FridgeRepository (Interface)"]
        MockRepo["MockFridgeRepository (In-Memory)"]
        ServerpodRepo["ServerpodFridgeRepository (API Call)"]
    end

    subgraph Generated_SDK ["Generated Monorepo Package"]
        ClientSDK["intelli_homemaker_client (Do Serverpod sinh tá»± Ä‘á»™ng)"]
    end

    Screen -->|"Láº¯ng nghe notifyListeners"| Controller
    Widgets -->|"Gá»i hÃ m: addItem, moveItem"| Controller
    Controller -->|"Sá»­ dá»¥ng"| Entities
    Controller -->|"Gá»i Interface"| Interface
    MockRepo -.->|"Thá»±c thi (implements)"| Interface
    ServerpodRepo -.->|"Thá»±c thi (implements)"| Interface
    ServerpodRepo -->|"Gá»i RPC / WebSocket"| ClientSDK
    Data_Layer -->|"Chuyá»ƒn DTO thÃ nh Entity"| Domain_Layer
```

#### SÆ¡ Ä‘á»“ trá»±c quan dáº¡ng Text (Hiá»ƒn thá»‹ ngay trÃªn má»i trÃ¬nh xem Markdown):

```
+-----------------------------------------------------------------------------------+
|                        1. PRESENTATION LAYER (UI & Widgets)                       |
|   FridgeScreen / RemindersScreen / FridgeCabinetView (2.5D) / EditorSheet         |
+-----------------------------------------------------------------------------------+
       | (Báº¯t sá»± kiá»‡n touch, drag, input)                ^ (Láº¯ng nghe notifyListeners)
       v                                                 |
+-----------------------------------------------------------------------------------+
|                    2. APPLICATION LAYER (State Controller / ViewModel)            |
|   FridgeController (ChangeNotifier)                                               |
|   - Quáº£n lÃ½ state: _isLoading, _searchQuery, _selectedMode, _items...             |
|   - Cung cáº¥p: filteredItems, totalItemsCount, expiringSoonCount...                 |
+-----------------------------------------------------------------------------------+
       |                                                 ^ (Tráº£ vá» dá»¯ liá»‡u Ä‘Ã£ map)
       | (Gá»i method qua Interface)                      |
       v                                                 |
+-----------------------------------------------------------------------------------+
|                        3. DATA LAYER (Repository Contract & Adapter)              |
|   FridgeRepository (Interface)                                                    |
|         ^                                            ^                            |
|         | (implements)                               | (implements)               |
|   MockFridgeRepository                         ServerpodFridgeRepository          |
|   (DÃ¹ng Ä‘á»ƒ test & cháº¡y dev)                    (DÃ¹ng khi káº¿t ná»‘i backend tháº­t)    |
+-----------------------------------------------------------------------------------+
                                                       | (Gá»i RPC / Protocol)
                                                       v
                                                 +--------------------------### 3.1. Táº§ng Domain (`domain/`) â€” Thá»±c thá»ƒ nghiá»‡p vá»¥ cá»‘t lÃµi
- **TrÃ¡ch nhiá»‡m:** Äá»‹nh nghÄ©a cÃ¡c thá»±c thá»ƒ (Entities), Value Objects vÃ  Enums Ä‘áº¡i diá»‡n cho nghiá»‡p vá»¥ cá»‘t lÃµi cá»§a tÃ­nh nÄƒng.
- **Äáº·c Ä‘iá»ƒm:** LÃ  mÃ£ nguá»“n Dart thuáº§n tÃºy, **100% khÃ´ng phá»¥ thuá»™c** vÃ o Flutter UI (`BuildContext`, `Widget`) vÃ  khÃ´ng phá»¥ thuá»™c vÃ o cÆ¡ sá»Ÿ dá»¯ liá»‡u hay thÆ° viá»‡n máº¡ng.
- **CÃ¡c thÃ nh pháº§n cá»¥ thá»ƒ trong `features/fridge/domain/`:**
  - [`FridgeItem`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/features/fridge/domain/fridge_item.dart): Thá»±c pháº©m trong kho, bao gá»“m `id`, `foodId`, snapshot tÃªn/Ä‘Æ¡n vá»‹/icon, sá»‘ lÆ°á»£ng, háº¡n sá»­ dá»¥ng, ghi chÃº (Ä‘Ã£ loáº¡i bá» cÃ¡c trÆ°á»ng `zone, x, y, zIndex` phá»¥c vá»¥ 2.5D trÆ°á»›c Ä‘Ã¢y).
  - [`FoodCatalogItem`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/features/fridge/domain/food_catalog_item.dart): MÃ³n Äƒn thuá»™c danh má»¥c chuáº©n cá»§a há»‡ sinh thÃ¡i gia Ä‘Ã¬nh (Admin Catalog).
  - [`ReminderPreferences`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/features/fridge/domain/reminder_preferences.dart): Cáº¥u hÃ¬nh ngÆ°á»i dÃ¹ng cho kÃªnh nháº¯c nhá»Ÿ vÃ  cÃ¡c má»‘c thá»i gian bÃ¡o trÆ°á»›c.
  - *LÆ°u Ã½:* CÃ¡c enum 2.5D cÅ© (`FridgeZone`, `FridgeViewMode`) Ä‘Ã£ bá»‹ loáº¡i bá» hoÃ n toÃ n khá»i kiáº¿n trÃºc target.
- **CÃ¡c thÃ nh pháº§n cá»¥ thá»ƒ trong `features/meal_plan/domain/`:**
  - `MealType`: Enum 3 bá»¯a Äƒn chÃ­nh (`breakfast`, `lunch`, `dinner`) kÃ¨m nhÃ£n hiá»ƒn thá»‹ tiáº¿ng Viá»‡t.
  - `MealDish`: Metadata mÃ³n Äƒn hiá»ƒn thá»‹ trong káº¿ hoáº¡ch (`id`, `name`, `suggestedMealType`, `preparationMinutes`, `imageAssetPath`...).
  - `PlannedMeal`: Thá»±c thá»ƒ liÃªn káº¿t giá»¯a ngÃ y theo lá»‹ch Ä‘á»‹a phÆ°Æ¡ng, bá»¯a Äƒn (`MealType`) vÃ  mÃ³n Äƒn (`dishId`).

### 3.2. Táº§ng Data (`data/`) â€” Há»£p Ä‘á»“ng Dá»¯ liá»‡u & Nguá»“n lÆ°u trá»¯
- **TrÃ¡ch nhiá»‡m:** Trá»«u tÆ°á»£ng hÃ³a nguá»“n gá»‘c cá»§a dá»¯ liá»‡u theo nguyÃªn lÃ½ **Dependency Inversion** (SOLID).
- **ThÃ nh pháº§n cáº¥u táº¡o:**
  1. **Contract Interfaces:** [`FridgeRepository`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/features/fridge/data/fridge_repository.dart) vÃ  `MealPlanRepository` (khai bÃ¡o cÃ¡c hÃ m async: `getAvailableDishes()`, `getPlanForDate()`, `addDish()`, `removeDish()`).
  2. **Mock Implementations:** [`MockFridgeRepository`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/features/fridge/data/mock_fridge_repository.dart) vÃ  `MockMealPlanRepository` (in-memory fixtures, guard chá»‘ng trÃ¹ng mÃ³n theo date + meal type + dish ID).
  3. **Real Implementations (TÆ°Æ¡ng lai):** Gá»i RPC method qua `intelli_homemaker_client` Ä‘á»ƒ giao tiáº¿p vá»›i mÃ¡y chá»§ Serverpod vÃ  cÆ¡ sá»Ÿ dá»¯ liá»‡u PostgreSQL.
- **Ranh giá»›i vá»›i `intelli_homemaker_client`:**
  - `intelli_homemaker_client` lÃ  mÃ£ mÃ¡y sinh tá»± Ä‘á»™ng (Generated Code), nghiÃªm cáº¥m sá»­a tay.
  - Táº§ng `data/` Ä‘Ã³ng vai trÃ² lÃ  chiáº¿c cáº§u ná»‘i (Adapter Pattern) duy nháº¥t Ä‘Æ°á»£c phÃ©p import `client`, nháº­n dá»¯ liá»‡u thÃ´ tá»« server vÃ  Ã¡nh xáº¡ (map) sang Domain Entity Ä‘á»ƒ phá»¥c vá»¥ app.

### 3.3. Táº§ng Application (`application/`) â€” Äiá»u phá»‘i Use-case & State Management
- **TrÃ¡ch nhiá»‡m:** Quáº£n lÃ½ toÃ n bá»™ vÃ²ng Ä‘á»i tráº¡ng thÃ¡i (State Lifecycle) cá»§a mÃ n hÃ¬nh vÃ  Ä‘iá»u phá»‘i cÃ¡c ca sá»­ dá»¥ng (Use Cases).
- **ThÃ nh pháº§n cá»¥ thá»ƒ:**
  - [`FridgeController`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/features/fridge/application/fridge_controller.dart): Káº¿ thá»«a `ChangeNotifier`; quáº£n lÃ½ `_isLoading`, `_errorMessage`, `_searchQuery`, `_selectedCategory`, danh sÃ¡ch items, danh má»¥c catalog, cáº¥u hÃ¬nh preferences; cung cáº¥p `filteredItems`, `categories` Ä‘á»™ng tá»« catalog; thá»±c thi `addItem()`, `updateItem()`, `setSearchQuery()`, `setCategory()`.
  - `MealPlanController`: Káº¿ thá»«a `ChangeNotifier`; quáº£n lÃ½ `selectedDate`, `availableDishes`, `selectedDayPlan`, `datesWithPlans`, `isLoading`, `errorMessage`; thá»±c thi `selectDate()`, `addDish()`, `removeDish()`, `retry()`.

### 3.4. Táº§ng Presentation (`presentation/`) â€” Giao diá»‡n & Tráº£i nghiá»‡m NgÆ°á»i dÃ¹ng
- **TrÃ¡ch nhiá»‡m:** Chá»‰ táº­p trung vÃ o viá»‡c render hÃ¬nh áº£nh, nháº­n diá»‡n thao tÃ¡c cá»­ chá»‰ (Gestures), hiá»‡u á»©ng chuyá»ƒn cáº£nh vÃ  pháº£n há»“i xÃºc giÃ¡c.
- **NguyÃªn táº¯c "Giao diá»‡n tinh gá»n" (Thin UI):** CÃ¡c Widget khÃ´ng chá»©a báº¥t ká»³ logic tÃ­nh toÃ¡n máº¡ng, lá»c dá»¯ liá»‡u hay thuáº­t toÃ¡n nÃ o. ChÃºng chá»‰ Ä‘á»c state tá»« `controller` vÃ  gá»i láº¡i method cá»§a `controller` khi cÃ³ sá»± kiá»‡n tá»« ngÆ°á»i dÃ¹ng.
- **ThÃ nh pháº§n tiÃªu biá»ƒu:**
  - MÃ n hÃ¬nh Fridge: [`FridgeScreen`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/features/fridge/presentation/fridge_screen.dart) (Grid 2 cá»™t responsive, category filter pills, search dropbar, Add Food CTA), [`RemindersScreen`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/features/fridge/presentation/reminders_screen.dart), [`ReminderSettingsScreen`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/features/fridge/presentation/reminder_settings_screen.dart).
  - Modal sheets Fridge: [`CatalogFoodPickerSheet`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/catalog_food_picker_sheet.dart), [`FridgeItemEditorSheet`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/features/fridge/presentation/widgets/fridge_item_editor_sheet.dart).
  - MÃ n hÃ¬nh Meal Plan: `MealPlanScreen` (Calendar 7 ngÃ y kÃ¨m month navigation, 3 sections Breakfast/Lunch/Dinner, Dish cards kÃ¨m nÃºt xÃ³a, Add Dish bottom sheet picker).
  - *Ghi chÃº:* ToÃ n bá»™ cÃ¡c widget 2.5D cÅ© (`FridgeCabinetView`, `FridgeCabinetPainter`, `FridgeItemSprite`, `FridgeModeSwitcher`) Ä‘Ã£ bá»‹ bÃ£i bá».

---

## 4. LÃ½ do lá»±a chá»n Kiáº¿n trÃºc nÃ y (Why this Architecture?)

### 4.1. Kháº£ nÄƒng phÃ¡t triá»ƒn Ä‘á»™c láº­p & song song (Parallel Development)
- **Váº¥n Ä‘á» thÆ°á»ng gáº·p:** Trong cÃ¡c dá»± Ã¡n fullstack Flutter + Serverpod, Frontend thÆ°á»ng xuyÃªn bá»‹ táº¯c ngháº½n (block) vÃ  pháº£i chá» Backend thiáº¿t káº¿ database, viáº¿t endpoint vÃ  sinh client SDK.
- **Giáº£i phÃ¡p cá»§a kiáº¿n trÃºc nÃ y:** Nhá» cÃ³ interface `FridgeRepository`, `MealPlanRepository` vÃ  cÃ¡c mock repository tÆ°Æ¡ng á»©ng, toÃ n bá»™ giao diá»‡n phá»©c táº¡p (APP-013 Fridge Grid, APP-014 Reminders, APP-015 Settings, APP-025 Meal Plan) Ä‘á»u Ä‘Æ°á»£c phÃ¡t triá»ƒn vÃ  cháº¡y mÆ°á»£t mÃ  ngay trÃªn Flutter mÃ  khÃ´ng cáº§n chá» Backend hoÃ n thÃ nh endpoint nÃ o.

### 4.2. Kháº£ nÄƒng Kiá»ƒm thá»­ tá»± Ä‘á»™ng vÆ°á»£t trá»™i (100% Testability)
- **Kiá»ƒm thá»­ Unit & Widget:** Náº¿u gá»i tháº³ng `client` máº¡ng trong Widget, má»i bÃ i test tá»± Ä‘á»™ng (`flutter test`) sáº½ crash ngay láº­p tá»©c vÃ¬ khÃ´ng cÃ³ mÃ¡y chá»§ vÃ  database PostgreSQL thá»±c sá»±.
- **Bá»™ kiá»ƒm thá»­ tá»± Ä‘á»™ng cá»§a dá»± Ã¡n:**
  - `fridge_controller_test.dart` (Test nghiá»‡p vá»¥ thÃªm/sá»­a, lá»c category, tÃ¬m kiáº¿m).
  - `fridge_screen_test.dart` (Test Grid 2 cá»™t, category filter, tÃ¬m kiáº¿m, má»Ÿ modal).
  - `catalog_picker_and_editor_test.dart` (Test ranh giá»›i danh má»¥c chuáº©n, khÃ´ng táº¡o catalog item má»›i).
  - `reminders_screen_test.dart` (Test bá»™ lá»c thá»i háº¡n vÃ  mÃ n hÃ¬nh cÃ i Ä‘áº·t).
  - `meal_plan_controller_test.dart` (Test táº£i káº¿ hoáº¡ch, Ä‘á»•i ngÃ y, guard trÃ¹ng mÃ³n, thÃªm/xÃ³a mÃ³n).
  - `meal_plan_components_test.dart` (Test cÃ¡c component calendar, section, dish card, picker).
  - `meal_plan_screen_test.dart` (Test toÃ n bá»™ luá»“ng giao diá»‡n Meal Plan APP-025).
  - `app_shell_test.dart` (Test Ä‘iá»u hÆ°á»›ng 5 tab vÃ  giá»¯ tráº¡ng thÃ¡i giá»¯a cÃ¡c tab).
  - `shared_widgets_test.dart` (Test cÃ¡c component dÃ¹ng chung).

### 4.3. Ná»‘i Backend tháº­t chá»‰ tá»‘n "ÄÃºng 1 DÃ²ng Code" (Zero-impact Backend Migration)
Khi giai Ä‘oáº¡n Backend hoÃ n táº¥t vÃ  cÃ³ cÃ¡c endpoint Serverpod, quy trÃ¬nh ná»‘i Backend diá»…n ra an toÃ n tuyá»‡t Ä‘á»‘i:
1. Táº¡o class `ServerpodFridgeRepository implements FridgeRepository`.
2. Thay tháº¿ repository táº¡i Ä‘iá»ƒm khá»Ÿi táº¡o duy nháº¥t trong [`main.dart`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/main.dart):
   ```dart
   // Thay vÃ¬:
   repository: MockFridgeRepository(),
   // Chuyá»ƒn sang:
   repository: ServerpodFridgeRepository(client: client),
   ```
3. **100% cÃ¡c mÃ n hÃ¬nh, Widget, Painter, Sheet khÃ´ng pháº£i sá»­a dÃ¹ chá»‰ má»™t dáº¥u cháº¥m!**

### 4.4. TrÃ¡nh "Fat Widget" & Spaghetti Code
Náº¿u khÃ´ng chia táº§ng, má»™t file `StatefulWidget` sáº½ pháº£i:
- Chá»©a URL káº¿t ná»‘i API Serverpod.
- Báº¯t lá»—i ngoáº¡i lá»‡ `try-catch` máº¡ng.
- Xá»­ lÃ½ thuáº­t toÃ¡n lá»c chuá»—i tiáº¿ng Viá»‡t khi tÃ¬m kiáº¿m.
- Xá»­ lÃ½ tá»a Ä‘á»™ pixel kÃ©o tháº£.
- Render hÃ ng trÄƒm widget con.
Äiá»u nÃ y dáº«n Ä‘áº¿n cÃ¡c file dÃ i tá»« 2.000 Ä‘áº¿n 3.000 dÃ²ng code, cá»±c ká»³ khÃ³ Ä‘á»c, tiá»m áº©n lá»—i rÃ² rá»‰ bá»™ nhá»› (memory leaks) vÃ  khÃ´ng ai dÃ¡m báº£o trÃ¬ sau nÃ y. Kiáº¿n trÃºc 4 táº§ng giá»¯ cho má»—i file cÃ³ Ä‘á»™ dÃ i vá»«a pháº£i (trung bÃ¬nh 150 - 300 dÃ²ng), nhiá»‡m vá»¥ duy nháº¥t (Single Responsibility).

### 4.5. ÄÆ¡n giáº£n, Native, KhÃ´ng láº¡m dá»¥ng thÆ° viá»‡n ngoÃ i
- **TuÃ¢n thá»§ Convention:** TÃ i liá»‡u [`flutter-serverpod-coding-conventions.md`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/docs/04.technical/00.convention/flutter-serverpod-coding-conventions.md) quy Ä‘á»‹nh rÃµ: *KhÃ´ng tá»± Ã½ cÃ i thÃªm cÃ¡c thÆ° viá»‡n quáº£n lÃ½ state náº·ng náº¿u chÆ°a thá»‘ng nháº¥t*.
- Sá»­ dá»¥ng trá»±c tiáº¿p `ChangeNotifier` vÃ  `ListenableBuilder` cá»§a Flutter SDK giÃºp dá»± Ã¡n:
  - Dung lÆ°á»£ng app nháº¹, thá»i gian compile nhanh.
  - Loáº¡i bá» hoÃ n toÃ n nguy cÆ¡ xung Ä‘á»™t phiÃªn báº£n dependency giá»¯a cÃ¡c package state management cá»§a bÃªn thá»© ba vá»›i Serverpod Flutter SDK.

---

## 5. Má»‘i quan há»‡ vá»›i ThÆ° viá»‡n `provider` (TÆ°Æ¡ng lai & Má»Ÿ rá»™ng)

Má»™t cÃ¢u há»i thÆ°á»ng gáº·p: **Náº¿u sau nÃ y dá»± Ã¡n quyáº¿t Ä‘á»‹nh cÃ i Ä‘áº·t vÃ  dÃ¹ng thÆ° viá»‡n `provider`, kiáº¿n trÃºc nÃ y cÃ³ bá»‹ phÃ¡ vá»¡ hay pháº£i bá» táº§ng `application/` khÃ´ng?**

**CÃ¢u tráº£ lá»i lÃ : KHÃ”NG Há»€ PHÃ Vá» , MÃ€ HOÃ€N TOÃ€N TÆ¯Æ NG THÃCH 100%!**

### Báº£ng Ä‘á»‘i chiáº¿u báº£n cháº¥t ká»¹ thuáº­t:

| Yáº¿u tá»‘ | Kiáº¿n trÃºc Native hiá»‡n táº¡i | Khi bá»• sung thÆ° viá»‡n `provider` |
| :--- | :--- | :--- |
| **Logic nghiá»‡p vá»¥** | `FridgeController extends ChangeNotifier` | `FridgeController extends ChangeNotifier` *(Giá»¯ nguyÃªn 100%)* |
| **ThÆ° má»¥c chá»©a** | `lib/features/fridge/application/` | Giá»¯ nguyÃªn `application/` hoáº·c Ä‘á»•i tÃªn thÃ nh `providers/` tÃ¹y sá»Ÿ thÃ­ch nhÃ³m |
| **Cung cáº¥p (Provide)** | Truyá»n qua constructor `FridgeScreen(controller: _controller)` | Bá»c `ChangeNotifierProvider(create: (_) => FridgeController(...))` á»Ÿ root |
| **Láº¯ng nghe (Consume)**| `ListenableBuilder(listenable: controller, builder: ...)` | `context.watch<FridgeController>()` hoáº·c `Consumer<FridgeController>` |

NhÆ° váº­y, `FridgeController` á»Ÿ táº§ng `application/` **vá»‘n dÄ© Ä‘Ã£ lÃ  má»™t Provider hoÃ n chá»‰nh**. ThÆ° viá»‡n `provider` náº¿u Ä‘Æ°á»£c thÃªm vÃ o chá»‰ Ä‘Ã³ng vai trÃ² lÃ  cÃ´ng cá»¥ truyá»n Ä‘á»‘i tÆ°á»£ng xuá»‘ng cÃ¢y Widget (Dependency Injection) thuáº­n tiá»‡n hÆ¡n, chá»© khÃ´ng thay Ä‘á»•i cáº¥u trÃºc phÃ¢n táº§ng nghiá»‡p vá»¥.

---

## 6. Káº¿t luáº­n & Khuyáº¿n nghá»‹

1. **TÃ­nh Ä‘Ãºng Ä‘áº¯n:** Kiáº¿n trÃºc **Feature-First Clean Architecture** káº¿t há»£p `domain`, `data`, `application`, `presentation` lÃ  lá»±a chá»n tá»‘i Æ°u nháº¥t cho Intelli Homemaker trong giai Ä‘oáº¡n phÃ¡t triá»ƒn song song Frontend - Backend.
2. **TÃ­nh chuáº©n hÃ³a:** ToÃ n bá»™ cÃ¡c module tiáº¿p theo cá»§a dá»± Ã¡n (XÃ¡c thá»±c ngÆ°á»i dÃ¹ng, ThÃ nh viÃªn gia Ä‘Ã¬nh, Gá»£i Ã½ thá»±c Ä‘Æ¡n, Lá»‹ch sinh hoáº¡t) Ä‘á»u Ä‘Æ°á»£c khuyáº¿n nghá»‹ Ã¡p dá»¥ng Ä‘á»“ng bá»™ cáº¥u trÃºc 4 táº§ng vÃ  táº­n dá»¥ng thÆ° viá»‡n tÃ¡i sá»­ dá»¥ng táº¡i [`lib/shared/`](file:///c:/nakiuebe/PTUDDNT/intelli_homemaker/intelli_homemaker_flutter/lib/shared/).
3. **TÃ­nh sáºµn sÃ ng cho Backend:** Khi team Serverpod hoÃ n táº¥t API, viá»‡c tÃ­ch há»£p sáº½ Ä‘Æ°á»£c thá»±c hiá»‡n táº¡i táº§ng `data/` vá»›i rá»§i ro há»“i quy (regression risk) báº±ng 0.
