enum FridgeZone {
  fresh(
    label: 'Ngăn mát',
    accessibleLabel: 'Ngăn làm mát, nhiệt độ thường dùng cho thực phẩm tươi',
  ),
  produce(
    label: 'Ngăn rau củ',
    accessibleLabel: 'Ngăn kéo bảo quản rau củ quả',
  ),
  freezer(
    label: 'Ngăn đông',
    accessibleLabel: 'Ngăn đông đá, nhiệt độ thấp dưới không độ C',
  );

  const FridgeZone({
    required this.label,
    required this.accessibleLabel,
  });

  final String label;
  final String accessibleLabel;
}
