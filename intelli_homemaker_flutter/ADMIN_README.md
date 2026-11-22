# Intelli Homemaker Admin (demo)

## Chạy

Từ thư mục `intelli_homemaker_flutter`:

```powershell
flutter run -d chrome -t lib/admin_main.dart
```

Build web: `flutter build web -t lib/admin_main.dart --output build/admin_web`.

## Phạm vi

- Tổng quan tính trực tiếp từ dữ liệu demo.
- Người dùng, thực phẩm và công thức: tìm kiếm, lọc trạng thái, thêm, sửa, xóa, kích hoạt và tạm ngưng.
- Dữ liệu chỉ nằm trong bộ nhớ và trở về mặc định khi tải lại. Đây không phải hệ thống xác thực hay phân quyền; chưa kết nối API Serverpod hoặc đồng bộ với app người dùng.
- Danh mục và vai trò trong form là dữ liệu demo tự do; quy tắc nghiệp vụ, kiểm tra email, phân quyền và lưu trữ cần được đặc tả trước khi kết nối backend.
