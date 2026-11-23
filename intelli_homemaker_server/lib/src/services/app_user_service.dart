import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

/// Quản lý bản ghi [AppUser] gắn với tài khoản đăng nhập (auth user).
///
/// Dự án chưa có hook tạo [AppUser] khi đăng ký, nên bản ghi được tạo lười
/// (lazy) ở lần đầu người dùng gọi một API cần đến nó.
class AppUserService {
  /// Lấy [AppUser] của [authUserId]; tạo mới nếu chưa có.
  ///
  /// Không gọi hàm này bên trong một transaction: khi hai request cùng tạo,
  /// insert thất bại làm hỏng transaction đang mở.
  Future<AppUser> getOrCreateByAuthUserId(
    Session session,
    UuidValue authUserId,
  ) async {
    final existing = await _findByAuthUserId(session, authUserId);
    if (existing != null) return existing;

    try {
      return await AppUser.db.insertRow(
        session,
        AppUser(authUserId: authUserId),
      );
    } on DatabaseException {
      // Unique index trên authUserId: request song song đã tạo trước.
      final created = await _findByAuthUserId(session, authUserId);
      if (created != null) return created;
      rethrow;
    }
  }

  /// Tìm [AppUser] theo email đăng nhập; `null` nếu không có tài khoản.
  Future<AppUser?> getOrCreateByEmail(Session session, String email) async {
    final normalized = email.trim().toLowerCase();
    final account = await EmailAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(normalized),
    );
    if (account == null) return null;
    return getOrCreateByAuthUserId(session, account.authUserId);
  }

  Future<AppUser?> _findByAuthUserId(Session session, UuidValue authUserId) {
    return AppUser.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(authUserId),
    );
  }
}
