enum FridgeViewMode {
  list(label: 'Danh sách'),
  cabinet(label: 'Tủ 2.5D');

  const FridgeViewMode({required this.label});

  final String label;
}
