import 'dart:async';
import 'package:flutter/foundation.dart' hide Category;
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';

import '../../client.dart';

enum AdminSection { overview, users, foods, recipes }

class AdminItem {
  AdminItem({
    this.id,
    required this.name,
    required this.detail,
    required this.extra,
    this.active = true,
  });

  UuidValue? id;
  String name;
  String detail;
  String extra;
  bool active;
}

class AdminStore extends ChangeNotifier {
  AdminStore() {
    if (!_connected) {
      _seedDemoData();
    }
  }

  bool get _connected => defaultAuthClient.isAuthenticated;

  final users = <AdminItem>[];
  final foods = <AdminItem>[];
  final recipes = <AdminItem>[];

  /// Dữ liệu thật từ endpoint Category & MeasuringUnit.
  final categories = <Category>[];
  final measuringUnits = <MeasuringUnit>[];

  String? errorMessage;

  void _seedDemoData() {
    users.addAll([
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
    ]);
    foods.addAll([
      AdminItem(name: 'Cà chua', detail: 'Rau củ', extra: 'kg'),
      AdminItem(name: 'Trứng gà', detail: 'Trứng & sữa', extra: 'quả'),
      AdminItem(name: 'Thịt heo', detail: 'Thịt & hải sản', extra: 'kg'),
      AdminItem(name: 'Sữa tươi', detail: 'Trứng & sữa', extra: 'hộp'),
      AdminItem(name: 'Cải bó xôi', detail: 'Rau củ', extra: 'bó'),
    ]);
    recipes.addAll([
      AdminItem(name: 'Canh cà chua trứng', detail: 'Món canh', extra: '20 phút'),
      AdminItem(name: 'Thịt kho trứng', detail: 'Món chính', extra: '45 phút'),
      AdminItem(name: 'Salad rau củ', detail: 'Món khai vị', extra: '15 phút'),
    ]);
  }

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

  Future<void> loadAll() async {
    if (!_connected) return;
    errorMessage = null;
    try {
      await Future.wait([
        _loadUsers(),
        _loadFoods(),
        _loadCategories(),
        _loadMeasuringUnits(),
        _loadRecipes(),
      ]);
    } catch (e) {
      errorMessage = _readableError(e);
    }
    notifyListeners();
  }

  void add(AdminSection section, AdminItem item) {
    if (!_connected) {
      items(section).add(item);
      notifyListeners();
      return;
    }
    unawaited(_runRemote(() async {
      switch (section) {
        case AdminSection.users:
          final found = await client.userAdmin.findByEmail(item.detail);
          if (found == null) {
            throw Exception('Không tìm thấy tài khoản với email ${item.detail}.');
          }
          if (_wantsAdmin(item.extra)) {
            await client.userAdmin.setAdminRole(found.authUserId, true);
          }
          await _loadUsers();
        case AdminSection.foods:
          final created = await client.foodItemAdmin.create(
            item.name,
            description: item.detail.isEmpty ? null : item.detail,
          );
          final matchedCat = _findCategoryByName(item.detail);
          if (matchedCat?.id != null && created.id != null) {
            await client.categoryAdmin.assignFoodItem(
              matchedCat!.id!,
              created.id!,
            );
          }
          await _loadFoods();
        case AdminSection.recipes:
        case AdminSection.overview:
          break;
      }
    }));
  }

  void update(
    AdminSection section,
    AdminItem item, {
    required String name,
    required String detail,
    required String extra,
  }) {
    if (!_connected) {
      item.name = name;
      item.detail = detail;
      item.extra = extra;
      notifyListeners();
      return;
    }
    final id = item.id;
    if (id == null) return;
    unawaited(_runRemote(() async {
      switch (section) {
        case AdminSection.users:
          await client.userAdmin.setAdminRole(id, _wantsAdmin(extra));
          await _loadUsers();
        case AdminSection.foods:
          await client.foodItemAdmin.update(
            id,
            name,
            description: detail.isEmpty ? null : detail,
          );
          await _loadFoods();
        case AdminSection.recipes:
        case AdminSection.overview:
          break;
      }
    }));
  }

  void remove(AdminSection section, AdminItem item) {
    if (!_connected) {
      items(section).remove(item);
      notifyListeners();
      return;
    }
    final id = item.id;
    if (id == null) return;
    unawaited(_runRemote(() async {
      switch (section) {
        case AdminSection.users:
          await client.userAdmin.deleteUser(id);
          await _loadUsers();
        case AdminSection.foods:
          await client.foodItemAdmin.delete(id);
          await _loadFoods();
        case AdminSection.recipes:
        case AdminSection.overview:
          break;
      }
    }));
  }

  void toggle(AdminItem item) {
    if (!_connected || !users.contains(item) || item.id == null) {
      item.active = !item.active;
      notifyListeners();
      return;
    }
    unawaited(_runRemote(() async {
      await client.userAdmin.setBlocked(item.id!, item.active);
      await _loadUsers();
    }));
  }

  // Nối endpoint Category 
  Future<void> createCategory(String name, {String? description}) =>
      _runRemote(() async {
        await client.categoryAdmin.create(name, description: description);
        await _loadCategories();
      });

  Future<void> updateCategory(
    UuidValue id,
    String name, {
    String? description,
  }) => _runRemote(() async {
    await client.categoryAdmin.update(id, name, description: description);
    await _loadCategories();
  });

  Future<void> deleteCategory(UuidValue id) => _runRemote(() async {
    await client.categoryAdmin.delete(id);
    await _loadCategories();
  });

  // Nối endpoint MeasuringUnit
  Future<void> createMeasuringUnit(
    String name, {
    required UuidValue baseUnitId,
    double? scaleFactor,
  }) => _runRemote(() async {
    await client.measuringUnitAdmin.create(
      name,
      baseUnitId: baseUnitId,
      scaleFactor: scaleFactor,
    );
    await _loadMeasuringUnits();
  });

  Future<void> updateMeasuringUnit(
    UuidValue id,
    String name, {
    required UuidValue baseUnitId,
    double? scaleFactor,
  }) => _runRemote(() async {
    await client.measuringUnitAdmin.update(
      id,
      name,
      baseUnitId: baseUnitId,
      scaleFactor: scaleFactor,
    );
    await _loadMeasuringUnits();
  });

  Future<void> deleteMeasuringUnit(UuidValue id) => _runRemote(() async {
    await client.measuringUnitAdmin.delete(id);
    await _loadMeasuringUnits();
  });

  // Private loaders

  Future<void> _loadUsers() async {
    final list = await client.userAdmin.listUsers(limit: 100);
    final mapped = await Future.wait(
      list.map((u) async {
        final email = await client.userAdmin.getEmail(u.authUserId);
        final scopes = u.authUser?.scopeNames ?? const <String>[];
        final isAdmin =
            scopes.contains('serverpod.admin') || scopes.contains('admin');
        return AdminItem(
          id: u.authUserId,
          name: email != null ? email.split('@').first : 'User #${u.id}',
          detail: email ?? u.authUserId.uuid,
          extra: isAdmin ? 'Quản trị viên' : 'Thành viên',
          active: !(u.authUser?.blocked ?? false),
        );
      }),
    );
    users
      ..clear()
      ..addAll(mapped);
  }

  Future<void> _loadFoods() async {
    final list = await client.foodItem.search(limit: 100);
    foods
      ..clear()
      ..addAll(
        list.map(
          (f) => AdminItem(
            id: f.id,
            name: f.name,
            detail: f.description ?? 'Thực phẩm hệ thống',
            extra: 'Hệ thống',
          ),
        ),
      );
  }

  Future<void> _loadCategories() async {
    final list = await client.category.search(limit: 100);
    categories
      ..clear()
      ..addAll(list);
  }

  Future<void> _loadMeasuringUnits() async {
    final list = await client.measuringUnit.list(limit: 100);
    measuringUnits
      ..clear()
      ..addAll(list);
  }

  Future<void> _loadRecipes() async {
    final list = await client.mealRecipe.list(limit: 100);
    recipes
      ..clear()
      ..addAll(
        list.map(
          (r) => AdminItem(
            id: r.id,
            name: 'Công thức #${r.id?.uuid.substring(0, 6) ?? ''}',
            detail: '${r.ingredients.length} nguyên liệu',
            extra: '${r.step.length} bước',
          ),
        ),
      );
  }

  Future<void> _runRemote(Future<void> Function() action) async {
    errorMessage = null;
    try {
      await action();
    } catch (e) {
      errorMessage = _readableError(e);
    }
    notifyListeners();
  }

  Category? _findCategoryByName(String name) {
    final target = name.trim().toLowerCase();
    for (final c in categories) {
      if (c.name.trim().toLowerCase() == target) return c;
    }
    return null;
  }

  bool _wantsAdmin(String roleText) {
    final text = roleText.trim().toLowerCase();
    return text.contains('admin') || text.contains('quản trị');
  }

  String _readableError(Object e) {
    final text = e.toString();
    if (text.contains('403') || text.contains('Insufficient')) {
      return 'Tài khoản chưa có quyền quản trị (Scope.admin).';
    }
    return 'Lỗi kết nối API: $text';
  }
}