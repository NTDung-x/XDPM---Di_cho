# APP-013 â€” Thiáº¿t káº¿ tá»§ láº¡nh vÃ  nháº¯c háº¡n sá»­ dá»¥ng

**Tráº¡ng thÃ¡i:** Draft â€” UI reference cáº­p nháº­t theo Figma Make
**Pháº¡m vi:** Inventory dáº¡ng danh sÃ¡ch/grid, nháº¯c thá»±c pháº©m sáº¯p háº¿t háº¡n, cÃ i Ä‘áº·t nháº¯c nhá»Ÿ
**Ná»n táº£ng:** Flutter mobile, backend Serverpod
**Asset:** [Figma Make adaptation](../assets/figma-adaptation/README.md)

> Quyáº¿t Ä‘á»‹nh ngÃ y 2026-10-08: bá» Tá»§ láº¡nh 2.5D khá»i thiáº¿t káº¿; APP-013 dÃ¹ng grid item nhÆ° Figma Make. KhÃ´ng thay Ä‘á»•i API, schema hoáº·c nghiá»‡p vá»¥ chÆ°a Ä‘Æ°á»£c duyá»‡t. 2.5D khÃ´ng cÃ²n lÃ  mode, interaction, acceptance condition hay open question.

## 1. Má»¥c tiÃªu vÃ  ranh giá»›i

NgÆ°á»i dÃ¹ng xem/tÃ¬m thá»±c pháº©m hiá»‡n cÃ³, thÃªm tá»« danh má»¥c admin, sá»­a sá»‘ lÆ°á»£ng/ngÃ y háº¿t háº¡n/ghi chÃº theo contract Ä‘Æ°á»£c duyá»‡t, vÃ  theo dÃµi nháº¯c háº¡n.

NgÆ°á»i dÃ¹ng khÃ´ng táº¡o food catalog item táº¡i khu vá»±c tá»§ láº¡nh. TÃªn, áº£nh, Ä‘Æ¡n vá»‹ vÃ  danh má»¥c láº¥y tá»« catalog quáº£n trá»‹. Thiáº¿t káº¿ chá»‰ thÃªm item catalog vÃ o inventory hoáº·c cáº­p nháº­t dá»¯ liá»‡u inventory Ä‘Æ°á»£c phÃ©p.

## 2. Cáº¥u trÃºc vÃ  Ä‘iá»u hÆ°á»›ng

| ID | MÃ n hÃ¬nh | Vai trÃ² |
|---|---|---|
| APP-013 | My Fridge | Xem/tÃ¬m/lá»c item; thÃªm/sá»­a inventory |
| APP-014 | Reminders | Xem item sáº¯p háº¿t háº¡n, nhÃ³m theo thá»i Ä‘iá»ƒm |
| APP-015 | Reminder Settings | Cáº¥u hÃ¬nh tÃ¹y chá»n nháº¯c |

- Fridge grid cÃ³ category filter **All / Vegetables / Meat / Dairy**, Search vÃ  CTA **Add Food**.
- Cháº¡m item má»Ÿ Food details. Add Food má»Ÿ chá»n thá»±c pháº©m rá»“i form inventory.
- Tab Reminders má»Ÿ APP-014 thÃ´ng qua action/badge nháº¯c nhá»Ÿ trÃªn App Bar cá»§a Fridge; cÃ i Ä‘áº·t tá»« APP-014 má»Ÿ APP-015; back quay láº¡i danh sÃ¡ch reminders hoáº·c Fridge.
- Reminder item má»Ÿ Ä‘Ãºng food details hoáº·c edit flow.
- Shell á»©ng dá»¥ng sá»­ dá»¥ng bottom nav 5 má»¥c Home / Tasks / Fridge / Plan / Settings theo prototype Figma. Trong giai Ä‘oáº¡n nÃ y, Fridge (index 2) vÃ  Plan (index 3) hoáº¡t Ä‘á»™ng Ä‘áº§y Ä‘á»§; Home, Tasks, Settings hiá»ƒn thá»‹ placeholder rÃµ rÃ ng. Reminders Ä‘Æ°á»£c truy cáº­p tá»« Fridge vÃ  dÃ¹ng chung `FridgeController`.

```mermaid
flowchart TD
  Fridge[APP-013 My Fridge] -->|Search / category| Fridge
  Fridge -->|Tap item| Detail[APP-019 Food details]
  Fridge -->|Add Food| Catalog[APP-017 Choose Food]
  Catalog --> Editor[APP-018 Add Food]
  Detail -->|Edit| Editor
  Editor --> Fridge
  Fridge -->|Reminders action/badge| Reminders[APP-014 Reminders]
  Reminders -->|Tap item| Detail
  Reminders -->|Settings| Settings[APP-015 Reminder Settings]
  Settings --> Reminders
```

## 3. NgÃ´n ngá»¯ hÃ¬nh áº£nh

APP-013 láº¥y theme Figma Make:

| Token | MÃ u | DÃ¹ng cho |
|---|---|---|
| Brand | `#16A34A` | CTA, active state |
| Green light | `#22C55E` | Accent |
| Green deep | `#15803D` | NhÃ£n/icon nháº¥n |
| Background | `#F5F8F4` | Canvas |
| Surface | `#FFFFFF` | Card, input |
| Pale green | `#DCFCE7` | Active chip, ná»n icon |
| Outline | `#E6ECE7` | Viá»n vÃ  separator |
| Text primary | `#10281A` | Ná»™i dung |
| Text secondary | `#6B7F73` | Metadata/hint |
| Danger | `#E5484D` | Háº¡n gáº§n, lá»—i |

- Body font Plus Jakarta Sans; heading font Bricolage Grotesque.
- Card tráº¯ng bo gÃ³c lá»›n; spacing thoÃ¡ng; status chip cÃ³ text vÃ  mÃ u; category icon dÃ¹ng nÃ©t pháº³ng.
- VÃ¹ng cháº¡m tá»‘i thiá»ƒu 48Ã—48 dp. Body text Ä‘áº¡t contrast má»¥c tiÃªu 4.5:1.
- Screen asset riÃªng: [05_fridge_list.png](../assets/figma-adaptation/png/05_fridge_list.png), [10_reminders.png](../assets/figma-adaptation/png/10_reminders.png), [11_reminder_settings.png](../assets/figma-adaptation/png/11_reminder_settings.png).

## 4. APP-013 â€” My Fridge

### Bá»‘ cá»¥c

1. App bar: **My Fridge**, Search vÃ  profile theo reference.
2. Category pills: **All**, **Vegetables**, **Meat**, **Dairy**.
3. CTA **Add Food**.
4. Helper text: **Press and hold a card for options.**
5. Grid 2 cá»™t; má»—i card cÃ³ category visual, food name, quantity/unit vÃ  expiry/freshness state.
6. Bottom nav theo surface hiá»‡n táº¡i; CTA khÃ´ng che item hoáº·c navigation.

### TÃ¬m kiáº¿m, lá»c vÃ  item action

- Search chá»‰ tÃ¬m trong inventory Ä‘ang lÆ°u; catalog admin chá»‰ Ä‘Æ°á»£c tÃ¬m khi thÃªm food.
- Category filter giá»›i háº¡n grid vÃ  khÃ´ng lÃ m máº¥t query khi Ä‘iá»u hÆ°á»›ng táº¡m thá»i.
- Cháº¡m card má»Ÿ APP-019; nháº¥n giá»¯ má»Ÿ item options theo interaction prototype.
- Empty inventory cÃ³ CTA Add Food; search/filter khÃ´ng cÃ³ káº¿t quáº£ cÃ³ thÃ´ng bÃ¡o khÃ´ng tÃ¬m tháº¥y vÃ  nÃºt xÃ³a filter/query.
- KhÃ´ng cÃ³ 2.5D mode, vá»‹ trÃ­ kÃ©o tháº£, táº§ng ngÄƒn hoáº·c chuyá»ƒn zone.

### Hiá»ƒn thá»‹ vÃ  sáº¯p xáº¿p

- Card hiá»ƒn thá»‹ food name, quantity + unit náº¿u catalog há»— trá»£, freshness/expiry label.
- NhÃ£n tráº¡ng thÃ¡i luÃ´n cÃ³ ná»™i dung chá»¯; mÃ u chá»‰ lÃ  kÃªnh bá»• sung.
- Quy táº¯c sort máº·c Ä‘á»‹nh cáº§n khá»›p requirement/API Ä‘Ã£ duyá»‡t; khÃ´ng suy diá»…n freshness tá»« áº£nh prototype.
- Chá»‰ cÃ³ má»™t inventory item cho má»—i food náº¿u contract hiá»‡n hÃ nh giá»¯ unique behavior. Nhiá»u lÃ´/háº¡n riÃªng cáº§n quyáº¿t Ä‘á»‹nh data model.

## 5. ThÃªm vÃ  sá»­a inventory

### ThÃªm

1. Cháº¡m **Add Food** â†’ APP-017 Choose Food.
2. Search/chá»n food cÃ³ sáºµn trong catalog admin; khÃ´ng cÃ³ thao tÃ¡c táº¡o food má»›i.
3. APP-018 Add Food cho nháº­p quantity náº¿u Ä‘Æ°á»£c há»— trá»£, expiry date vÃ  note.
4. Save thÃ nh cÃ´ng má»›i Ä‘Ã³ng form/cáº­p nháº­t grid. Lá»—i lÆ°u giá»¯ draft Ä‘á»ƒ retry.

### Sá»­a

- Má»Ÿ tá»« item details â†’ APP-018 Edit Food.
- Cho sá»­a field Ä‘Æ°á»£c phÃ©p theo catalog/API; khÃ´ng cho sá»­a `foodName`, image, category hoáº·c unit náº¿u catalog lÃ  nguá»“n sá»Ÿ há»¯u.
- Item bá»‹ xÃ³a khá»i catalog hoáº·c user máº¥t quyá»n truy cáº­p: bÃ¡o lá»—i vÃ  refresh inventory; khÃ´ng táº¡o item má»“ cÃ´i.

### Validation vÃ  state

- Loading list/catalog: skeleton, giá»¯ context.
- Empty/error state: cÃ³ text, CTA hoáº·c Retry.
- Required field, quantity bounds, expiry format/range láº¥y tá»« contract. Hiá»‡n contract chÆ°a chá»‘t semantics cho ngÃ y háº¿t háº¡n.
- TrÃ¹ng item: tuÃ¢n theo lá»—i vÃ  quy táº¯c API hiá»‡n hÃ nh; Æ°u tiÃªn má»Ÿ item hiá»‡n cÃ³ Ä‘á»ƒ sá»­a, khÃ´ng táº¡o báº£n sao ngáº§m.

## 6. APP-014 â€” Reminders

### Bá»‘ cá»¥c vÃ  hÃ nh vi

1. App bar **Reminders**, settings action má»Ÿ APP-015.
2. Summary cáº¥u hÃ¬nh hiá»‡n táº¡i, vÃ­ dá»¥ nháº¯c trÆ°á»›c 3 ngÃ y vÃ  giá» nháº¯c.
3. Filter **All / Expiring / Today / Expired**.
4. NhÃ³m item theo háº¡n; card cÃ³ tÃªn, quantity/location náº¿u Ä‘Æ°á»£c contract há»— trá»£, expiry vÃ  tráº¡ng thÃ¡i.
5. Cháº¡m card Ä‘i tá»›i item tÆ°Æ¡ng á»©ng trong Fridge.

- Loading: giá»¯ filter. Error: retry. Empty: CTA vá» Fridge.
- Date comparison dÃ¹ng timezone theo quyáº¿t Ä‘á»‹nh sáº£n pháº©m; chÆ°a chá»‘t.
- Notification OS bá»‹ tá»« chá»‘i khÃ´ng lÃ m máº¥t in-app reminder list. UI pháº£i pháº£n Ã¡nh permission tháº­t.
- Quy táº¯c láº·p notification cho food Ä‘Ã£ háº¿t háº¡n chÆ°a Ä‘Æ°á»£c chá»‘t.

## 7. APP-015 â€” Reminder Settings

- Master switch báº­t/táº¯t theo preference Ä‘Ã£ lÆ°u.
- Lead-time values (vÃ­ dá»¥ 1/3/7 ngÃ y hoáº·c ngÃ y háº¿t háº¡n) chá»‰ lÃ  option concept Ä‘áº¿n khi product duyá»‡t.
- Chá»n giá» báº±ng time picker theo timezone Ä‘Ã£ quyáº¿t Ä‘á»‹nh.
- In-app vÃ  device notifications lÃ  hai tráº¡ng thÃ¡i riÃªng; khÃ´ng giáº£ láº­p permission OS.
- Khi save, hiá»ƒn thá»‹ tráº¡ng thÃ¡i sau response. Offline/error khÃ´ng Ä‘Æ°á»£c bÃ¡o `Saved`.
- Master off lÃ m control con disabled; reminder list váº«n truy cáº­p Ä‘Æ°á»£c.

## 8. Contract vÃ  open questions

API bÃ i táº­p lá»›n cÃ³ create fridge item vá»›i `foodName`, `useWithin`, `quantity`; update cÃ³ `itemId`, `newNote`, `newQuantity`, `newUseWithin`, `newFoodName`; cÃ³ foods trong group, units/categories. API Ä‘Æ°á»£c cung cáº¥p chÆ°a mÃ´ táº£ ngÃ y háº¿t háº¡n tuyá»‡t Ä‘á»‘i, reminder list, notification schedule hoáº·c notification preferences. ÄÃ¢y lÃ  gap cáº§n thiáº¿t káº¿ Serverpod riÃªng, khÃ´ng suy ra tá»« mockup.

1. `useWithin` lÃ  sá»‘ ngÃ y ká»ƒ tá»« lÃºc thÃªm hay cáº§n lÆ°u ngÃ y háº¿t háº¡n tuyá»‡t Ä‘á»‘i?
2. Catalog cÃ³ cá» xÃ¡c Ä‘á»‹nh food nÃ o theo dÃµi quantity khÃ´ng? `unitName` hiá»‡n cÃ³ Ä‘á»§ Ä‘á»ƒ quyáº¿t Ä‘á»‹nh khÃ´ng?
3. CÃ³ giá»¯ má»™t item cho má»—i food hay cho nhiá»u lÃ´ theo expiry khÃ¡c nhau?
4. CÃ³ cáº§n field storage location trong list/form theo nghiá»‡p vá»¥ hiá»‡n hÃ nh khÃ´ng? Contract chÆ°a mÃ´ táº£.
5. Lead-time/giá» máº·c Ä‘á»‹nh lÃ  gÃ¬? Nháº¯c item Ä‘Ã£ háº¿t háº¡n cÃ³ láº·p khÃ´ng?
6. Notification dÃ¹ng in-app, local notification hay server schedule? OS permission xá»­ lÃ½ ra sao?
7. Confirm `APP-014` vÃ  `APP-015` khÃ´ng xung Ä‘á»™t registry ID.

KhÃ´ng thay Ä‘á»•i API, model hoáº·c database trong bÆ°á»›c design nÃ y.
