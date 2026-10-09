# FLOW-013 Ä‘áº¿n FLOW-023 â€” Figma Make adaptation

**Tráº¡ng thÃ¡i:** Screen hiá»‡n cÃ³ lÃ m design reference; module má»Ÿ rá»™ng vÃ  empty states lÃ  concept.
**Screen catalog:** [figma-make-adaptation.md](../04.screen/figma-make-adaptation.md)

## FLOW-013 â€” Fridge vÃ  food inventory

APP-013 My Fridge â†’ lá»c category / tÃ¬m kiáº¿m â†’ APP-019 Food details. ThÃªm: APP-013 â†’ APP-017 Choose Food â†’ APP-018 Add Food. Sá»­a tá»« APP-019 â†’ APP-018 Edit Food.

- Grid 2 cá»™t responsive (baseline 390 dp); khÃ´ng cÃ³ mode 2.5D, cabinet view, drag-and-drop hay tá»a Ä‘á»™ placement.
- Lá»c category Ä‘á»™c láº­p vá»›i tÃ¬m kiáº¿m query (tÃªn, ghi chÃº); clear query hoáº·c category khÃ´ng lÃ m máº¥t Ä‘iá»u kiá»‡n lá»c cÃ²n láº¡i; filter-empty cÃ³ CTA khÃ´i phá»¥c danh sÃ¡ch.
- ThÃªm thá»±c pháº©m: chá»‰ chá»n tá»« danh má»¥c chuáº©n admin (APP-017), khÃ´ng cho táº¡o má»›i food/category/unit/áº£nh; má»Ÿ APP-018 vá»›i quantity (khi catalog há»— trá»£), ngÃ y háº¿t háº¡n, ghi chÃº; lÆ°u thÃ nh cÃ´ng má»›i Ä‘Ã³ng form; lá»—i giá»¯ draft vÃ  cho phÃ©p retry.
- Sá»­a thá»±c pháº©m: má»Ÿ tá»« detail hoáº·c long-press card; chá»‰ cáº­p nháº­t cÃ¡c field inventory Ä‘Æ°á»£c phÃ©p; khÃ´ng cÃ³ thao tÃ¡c xÃ³a do chÆ°a cÃ³ há»£p Ä‘á»“ng API delete.
- Item card hiá»ƒn thá»‹ tÃªn, quantity/unit, nhÃ£n tráº¡ng thÃ¡i háº¡n sá»­ dá»¥ng báº±ng chá»¯ vÃ  mÃ u sáº¯c.
- Dá»¯ liá»‡u hoáº¡t Ä‘á»™ng qua `FridgeController` vÃ  `MockFridgeRepository` trong bá»™ nhá»› cho slice UI hiá»‡n táº¡i.

## FLOW-014 â€” Expiry Reminders

APP-014 Reminders â†’ food detail/fridge; APP-014 â†’ APP-015 Reminder Settings â†’ APP-014.

- Truy cáº­p tá»« Fridge qua action/badge trÃªn App Bar; dÃ¹ng chung `FridgeController`.
- Filter giá»¯ tráº¡ng thÃ¡i khi táº£i lá»—i; empty state dáº«n vá» Fridge.
- OS permission tá»« chá»‘i cÃ³ hÆ°á»›ng dáº«n; khÃ´ng hiá»ƒn thá»‹ tráº¡ng thÃ¡i báº­t sai.
- Schedule, channel vÃ  timezone cÃ²n chá» contract hiá»‡n hÃ nh.

## FLOW-016/020/021 â€” Auth

APP-016 Log in â†’ app shell. APP-020 Create account vÃ  APP-021 Reset password lÃ  concept cÃ¹ng theme.

- Validation táº¡i form; lá»—i khÃ´ng lÃ m máº¥t email, khÃ´ng tiáº¿t lá»™ account existence.
- Kiá»ƒm tra Serverpod Auth/provider trÆ°á»›c khi biáº¿n concept thÃ nh flow cháº¡y Ä‘Æ°á»£c.

## FLOW-017 â€” Home

APP-022 Home tá»•ng há»£p Tasks open, Expiring soon, Meals today, Today's meals, Use it up vÃ  Up next. Card Ä‘iá»u hÆ°á»›ng sang Tasks/Fridge/Plan. Lá»—i tá»«ng vÃ¹ng khÃ´ng khÃ³a dashboard (Placeholder trong slice nÃ y).

## FLOW-018 â€” Tasks

APP-023 Tasks: Family Group/Personal â†’ TO BUY/DONE â†’ mark state hoáº·c APP-024 Add Task. Form concept cÃ³ tÃªn, quantity/unit, due date, assignee (Placeholder trong slice nÃ y).

- Quyá»n, household scope, reminder, recurrence vÃ  semantics hoÃ n thÃ nh chÆ°a duyá»‡t.
- Save error giá»¯ draft; empty/error/loading lÃ  state riÃªng, khÃ´ng suy tá»« sá»‘ demo.

## FLOW-019 â€” Meal Plan vÃ  Recipes

APP-025 Meal Plan: chá»n ngÃ y â†’ Breakfast / Lunch / Dinner â†’ Add Dish (APP-025 Select dish picker) â†’ thÃªm vÃ o plan ngÃ y/bá»¯a; xÃ³a mÃ³n khá»i bá»¯a Äƒn.

- Hiá»ƒn thá»‹ ngÃ y Ä‘Æ°á»£c chá»n, Ä‘iá»u hÆ°á»›ng thÃ¡ng/tuáº§n vÃ  dáº£i ngÃ y 7 ngÃ y lÃ¢n cáº­n.
- Äá»•i ngÃ y táº£i láº¡i danh sÃ¡ch mÃ³n Ä‘Ã£ lÃªn lá»‹ch cá»§a 3 bá»¯a (Breakfast, Lunch, Dinner); retry khi lá»—i giá»¯ nguyÃªn selected date.
- ThÃªm mÃ³n: má»Ÿ bottom sheet picker chá»©a available dishes tá»« catalog; hiá»ƒn thá»‹ badge "Gá»£i Ã½" theo meal type vÃ  badge "ÄÃ£ thÃªm" náº¿u mÃ³n Ä‘Ã£ cÃ³ trong bá»¯a; guard khÃ´ng cho thÃªm trÃ¹ng dish vÃ o cÃ¹ng má»™t bá»¯a trong ngÃ y.
- XÃ³a mÃ³n: gá»i controller gá»¡ mÃ³n khá»i bá»¯a; náº¿u repository lá»—i, giá»¯ nguyÃªn mÃ³n trÃªn giao diá»‡n vÃ  hiá»ƒn thá»‹ thÃ´ng bÃ¡o lá»—i retryable.
- Dá»¯ liá»‡u hoáº¡t Ä‘á»™ng qua `MealPlanController` vÃ  `MockMealPlanRepository` trong bá»™ nhá»›; khÃ´ng cÃ³ Serverpod persistence, recipe CRUD hay shopping-list generation trong slice nÃ y.

## FLOW-020 â€” Family settings

APP-029 Overview & Family â†’ xem profile/member/meals; Add Family Member â†’ APP-030; chá»n member â†’ APP-031 Member settings.

- Role vÃ  invite chá»‰ lÃ  minh há»a; chÆ°a cÃ³ role matrix, expiry/revoke, authorization hoáº·c household switching contract (Placeholder trong slice nÃ y).

## FLOW-022 â€” Shopping List

APP-028 Shopping List â†” Shopping List empty. Concept cÃ³ group, quantity/unit, checked item vÃ  add action.

- KhÃ´ng káº¿t luáº­n list tá»± sinh tá»« plan; Ä‘á»“ng bá»™, merge/conflict vÃ  offline behavior chÆ°a quyáº¿t Ä‘á»‹nh.

## FLOW-023 â€” Fridge empty

APP-033 My Fridge empty â†’ Add Food â†’ FLOW-013. ÄÃ¢y lÃ  empty state concept theo theme; khÃ´ng Ä‘áº¡i diá»‡n dá»¯ liá»‡u máº·c Ä‘á»‹nh.

## Accessibility/responsive

- Má»i control cáº§n accessible label/value/state; expiry vÃ  status cÃ³ text ngoÃ i mÃ u; touch target tá»‘i thiá»ƒu 48 dp.
- Shell 5 tab chÃ­nh thá»©c: Home (0, placeholder), Tasks (1, placeholder), Fridge (2, active), Plan (3, active), Settings (4, placeholder). Chuyá»ƒn tab giá»¯ nguyÃªn state (search query, filter, selected date). Reminders má»Ÿ tá»« Fridge vÃ  chia sáº» cÃ¹ng controller.
- Artboard baseline 390Ã—844. Khi triá»ƒn khai, há»— trá»£ mÃ n háº¹p, safe area, keyboard vÃ  text scale.
