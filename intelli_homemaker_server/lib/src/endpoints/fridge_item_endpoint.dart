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

      final notifications = [
        for (final member in members)
          ScheduledNotifyInstance(
            description: 'Thực phẩm sắp hết hạn: $foodName',
            targetId: member.appUserId,
            scheduledAt: created.expiry,
          ),
      ];

      if (notifications.isNotEmpty) {
        await _notifications.createBatch(session, notifications);
      }
    }

    return created;
  }

  /// Cập nhật thực phẩm trong tủ lạnh.
  /// Không tự động thay đổi thông báo đã lập lịch trước đó.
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
    return _fridgeItems.update(session, item);
  }

  /// Xóa thực phẩm khỏi tủ lạnh theo [id].
  Future<bool> delete(Session session, UuidValue id) async {
    final currentUser = await _requireCurrentAppUser(session);
    final existing = await _fridgeItems.getById(session, id);
    if (existing == null) {
      throw const NotFoundException('Thực phẩm không tồn tại trong tủ lạnh.');
    }

    await _requireMembership(session, existing.familyId, currentUser.id!);
    return _fridgeItems.delete(session, id);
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
