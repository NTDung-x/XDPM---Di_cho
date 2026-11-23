import 'package:flutter/foundation.dart';

enum AdminSection { overview, users, foods, recipes }

class AdminItem {
  AdminItem({
    required this.name,
    required this.detail,
    required this.extra,
    this.active = true,
  });
  String name;
  String detail;
  String extra;
  bool active;
}

class AdminStore extends ChangeNotifier {
  final users = <AdminItem>[
    AdminItem(
      name: 'Nguyễn Minh Anh',
      detail: 'minhanh@example.com',
      extra: 'Thành viên',
    ),
    AdminItem(
      name: 'Trần Gia Huy',
      detail: 'giahuy@example.com',
      extra: 'Thành viên',
    ),
    AdminItem(
      name: 'Lê Thu Hà',
      detail: 'thuha@example.com',
      extra: 'Thành viên',
    ),
    AdminItem(
      name: 'Phạm Hoàng Nam',
      detail: 'hoangnam@example.com',
      extra: 'Thành viên',
      active: false,
    ),
  ];
  final foods = <AdminItem>[
    AdminItem(name: 'Cà chua', detail: 'Rau củ', extra: 'kg'),
    AdminItem(name: 'Trứng gà', detail: 'Trứng & sữa', extra: 'quả'),
    AdminItem(name: 'Thịt heo', detail: 'Thịt & hải sản', extra: 'kg'),
    AdminItem(name: 'Sữa tươi', detail: 'Trứng & sữa', extra: 'hộp'),
    AdminItem(name: 'Cải bó xôi', detail: 'Rau củ', extra: 'bó'),
  ];
  final recipes = <AdminItem>[
    AdminItem(name: 'Canh cà chua trứng', detail: 'Món canh', extra: '20 phút'),
    AdminItem(name: 'Thịt kho trứng', detail: 'Món chính', extra: '45 phút'),
    AdminItem(name: 'Salad rau củ', detail: 'Món khai vị', extra: '15 phút'),
  ];
  List<AdminItem> items(AdminSection section) => switch (section) {
    AdminSection.users => users,
    AdminSection.foods => foods,
    AdminSection.recipes => recipes,
    AdminSection.overview => [],
  };
  int get activeUsers => users.where((item) => item.active).length;
  List<AdminItem> search(AdminSection section, String query) {
    final term = query.trim().toLowerCase();
    return items(section)
        .where(
          (item) => '${item.name} ${item.detail} ${item.extra}'
              .toLowerCase()
              .contains(term),
        )
        .toList();
  }

  void add(AdminSection section, AdminItem item) {
    items(section).add(item);
    notifyListeners();
  }

  void update(
    AdminSection section,
    AdminItem item, {
    required String name,
    required String detail,
    required String extra,
  }) {
    item.name = name;
    item.detail = detail;
    item.extra = extra;
    notifyListeners();
  }

  void remove(AdminSection section, AdminItem item) {
    items(section).remove(item);
    notifyListeners();
  }

  void toggle(AdminItem item) {
    item.active = !item.active;
    notifyListeners();
  }
}
