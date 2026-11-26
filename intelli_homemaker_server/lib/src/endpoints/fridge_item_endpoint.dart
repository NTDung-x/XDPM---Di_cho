import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/fridge_item_service.dart';
import 'package:intelli_homemaker_server/src/services/scheduled_notify_instance_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// API quản lý thực phẩm trong tủ lạnh gia đình ([FridgeItem]).
///
/// Yêu cầu đăng nhập. Mọi thành viên trong nhóm gia đình đều có quyền xem, thêm,
/// sửa và xóa thực phẩm trong tủ lạnh của nhóm.
class FridgeItemEndpoint extends Endpoint {
  final FridgeItemService _fridgeItems = FridgeItemService();
  final FamilyGroupService _familyGroups = FamilyGroupService();
  final AppUserService _appUsers = AppUserService();
  final ScheduledNotifyInstanceService _notifications =
      ScheduledNotifyInstanceService();

  @override
  bool get requireLogin => true;

  /// Lấy danh sách thực phẩm trong tủ lạnh của nhóm gia đình [familyGroupId].
  Future<List<FridgeItem>> listByFamily(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final currentUser = await _requireCurrentAppUser(session);
    await _requireMembership(session, familyGroupId, currentUser.id!);

    return _fridgeItems.listForFamily(
      session,
      familyGroupId,
      limit: limit,
      offset: offset,
    );
  }

  /// Lấy chi tiết thực phẩm trong tủ lạnh theo [id].
  Future<FridgeItem> getById(Session session, UuidValue id) async {
    final currentUser = await _requireCurrentAppUser(session);
    final item = await _fridgeItems.getById(session, id);
    if (item == null) {
      throw const NotFoundException('Thực phẩm không tồn tại trong tủ lạnh.');
    }

    await _requireMembership(session, item.familyId, currentUser.id!);
    return item;
  }

  /// Thêm thực phẩm vào tủ lạnh.
  ///
  /// Nếu thực phẩm có hạn sử dụng (`expiry`), hệ thống sẽ tự động lên lịch thông báo
  /// nhắc hết hạn cho tất cả thành viên hiện tại trong nhóm gia đình.
  Future<FridgeItem> create(Session session, FridgeItem item) async {
    final currentUser = await _requireCurrentAppUser(session);
    await _requireMembership(session, item.familyId, currentUser.id!);

    final created = await _fridgeItems.create(session, item);

    if (created.expiry != null) {
      final food = await FoodItem.db.findById(session, created.foodItemId);
      final foodName = food?.name ?? 'Thực phẩm';

      final members = await _familyGroups.listMembers(
        session,
        created.familyId,
      );

      final now = DateTime.now();
      final remindAt = created.expiry!.subtract(const Duration(days: 3));
      final scheduledAt = remindAt.isBefore(now) ? now : remindAt;

      final notifications = [
        for (final member in members)
          ScheduledNotifyInstance(
            description: 'Thực phẩm sắp hết hạn: $foodName',
            targetId: member.appUserId,
            scheduledAt: scheduledAt,
          ),
      ];

      if (notifications.isNotEmpty) {
        await _notifications.createBatch(session, notifications);
      }
    }

    return created;
  }

  /// Cập nhật thực phẩm trong tủ lạnh.
  /// Tự động đồng bộ lại lịch thông báo nhắc hết hạn nếu hạn sử dụng thay đổi.
  Future<FridgeItem> update(Session session, FridgeItem item) async {
    final itemId = item.id;
    if (itemId == null) {
      throw const ValidationException('ID không được để trống.');
    }

    final currentUser = await _requireCurrentAppUser(session);
    final existing = await _fridgeItems.getById(session, itemId);
    if (existing == null) {
      throw const NotFoundException('Thực phẩm không tồn tại trong tủ lạnh.');
    }

    await _requireMembership(session, existing.familyId, currentUser.id!);
    final updated = await _fridgeItems.update(session, item);

    if (existing.expiry != updated.expiry) {
      final food = await FoodItem.db.findById(session, existing.foodItemId);
      final foodName = food?.name ?? 'Thực phẩm';
      if (existing.expiry != null) {
        await _deleteNotificationsForItem(
          session,
          existing.familyId,
          foodName,
          existingExpiry: existing.expiry,
        );
      }

      if (updated.expiry != null) {
        final members = await _familyGroups.listMembers(
          session,
          updated.familyId,
        );
        final now = DateTime.now();
        final remindAt = updated.expiry!.subtract(const Duration(days: 3));
        final scheduledAt = remindAt.isBefore(now) ? now : remindAt;

        final notifications = [
          for (final member in members)
            ScheduledNotifyInstance(
              description: 'Thực phẩm sắp hết hạn: $foodName',
              targetId: member.appUserId,
              scheduledAt: scheduledAt,
            ),
        ];

        if (notifications.isNotEmpty) {
          await _notifications.createBatch(session, notifications);
        }
      }
    }

    return updated;
  }

  /// Xóa thực phẩm khỏi tủ lạnh theo [id].
  /// Tự động xóa thông báo nhắc hết hạn tương ứng.
  Future<bool> delete(Session session, UuidValue id) async {
    final currentUser = await _requireCurrentAppUser(session);
    final existing = await _fridgeItems.getById(session, id);
    if (existing == null) {
      throw const NotFoundException('Thực phẩm không tồn tại trong tủ lạnh.');
    }

    await _requireMembership(session, existing.familyId, currentUser.id!);
    if (existing.expiry != null) {
      final food = await FoodItem.db.findById(session, existing.foodItemId);
      final foodName = food?.name ?? 'Thực phẩm';
      await _deleteNotificationsForItem(
        session,
        existing.familyId,
        foodName,
        existingExpiry: existing.expiry,
      );
    }

    return _fridgeItems.delete(session, id);
  }

  Future<void> _deleteNotificationsForItem(
    Session session,
    UuidValue familyId,
    String foodName, {
    DateTime? existingExpiry,
  }) async {
    if (existingExpiry == null) return;
    final members = await _familyGroups.listMembers(session, familyId);
    final memberIds = members.map((m) => m.appUserId).toSet();
    if (memberIds.isEmpty) return;

    final expectedRemindAt = existingExpiry.subtract(const Duration(days: 3));
    final expectedDesc = 'Thực phẩm sắp hết hạn: $foodName';
    final notis = await ScheduledNotifyInstance.db.find(
      session,
      where: (t) =>
          t.targetId.inSet(memberIds) & t.description.equals(expectedDesc),
    );

    final byMember = <int, List<ScheduledNotifyInstance>>{};
    for (final n in notis) {
      if (n.id == null) continue;
      byMember.putIfAbsent(n.targetId, () => []).add(n);
    }

    for (final entry in byMember.entries) {
      final candidates = entry.value;
      final exact = candidates.where((n) {
        final s = n.scheduledAt;
        if (s == null) return false;
        return (s.difference(expectedRemindAt).inMilliseconds).abs() <= 5000;
      }).toList();

      ScheduledNotifyInstance? toDelete;
      if (exact.isNotEmpty) {
        toDelete = exact.first;
      } else {
        final clamped = candidates.where((n) {
          final s = n.scheduledAt;
          if (s == null) return false;
          return expectedRemindAt.isBefore(s) && !s.isAfter(existingExpiry);
        }).toList();
        if (clamped.isNotEmpty) {
          toDelete = clamped.first;
        }
      }

      if (toDelete != null) {
        await ScheduledNotifyInstance.db.deleteRow(session, toDelete);
      }
    }
  }

  Future<AppUser> _requireCurrentAppUser(Session session) async {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw const ForbiddenException('Yêu cầu đăng nhập.');
    }
    return _appUsers.getOrCreateByAuthUserId(session, authInfo.authUserId);
  }

  Future<void> _requireMembership(
    Session session,
    UuidValue familyGroupId,
    int appUserId,
  ) async {
    final isMember = await _familyGroups.isMember(
      session,
      familyGroupId,
      appUserId,
    );
    if (!isMember) {
      throw const ForbiddenException(
        'Bạn không phải là thành viên của nhóm gia đình này.',
      );
    }
  }
}
