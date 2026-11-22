import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/admin/admin_store.dart';

void main() {
  test('catalog CRUD and search update mock data', () {
    final store = AdminStore();
    final initial = store.foods.length;
    final item = AdminItem(name: 'Bí đỏ', detail: 'Rau củ', extra: 'kg');
    store.add(AdminSection.foods, item);
    expect(store.search(AdminSection.foods, 'bí đỏ'), contains(item));
    store.update(
      AdminSection.foods,
      item,
      name: 'Bí xanh',
      detail: 'Rau củ',
      extra: 'kg',
    );
    expect(store.search(AdminSection.foods, 'bí xanh'), contains(item));
    store.remove(AdminSection.foods, item);
    expect(store.foods.length, initial);
  });
  test('status changes are reflected in active count', () {
    final store = AdminStore();
    final user = store.users.first;
    final count = store.activeUsers;
    store.toggle(user);
    expect(store.activeUsers, count - 1);
  });
}
