import 'package:flutter/foundation.dart';
import 'fridge_zone.dart';

@immutable
class FridgeItem {
  const FridgeItem({
    required this.id,
    required this.foodId,
    required this.name,
    required this.iconKey,
    this.unitName,
    this.quantity,
    this.expiryDate,
    required this.note,
    required this.zone,
    required this.x,
    required this.y,
    required this.zIndex,
  });

  final String id;
  final String foodId;
  final String name;
  final String iconKey;
  final String? unitName;
  final double? quantity;
  final DateTime? expiryDate;
  final String note;
  final FridgeZone zone;
  final double x; // normalized 0..1 in zone
  final double y; // normalized 0..1 in zone
  final int zIndex;

  FridgeItem copyWith({
    String? id,
    String? foodId,
    String? name,
    String? iconKey,
    String? unitName,
    double? quantity,
    DateTime? expiryDate,
    String? note,
    FridgeZone? zone,
    double? x,
    double? y,
    int? zIndex,
  }) {
    return FridgeItem(
      id: id ?? this.id,
      foodId: foodId ?? this.foodId,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      unitName: unitName ?? this.unitName,
      quantity: quantity ?? this.quantity,
      expiryDate: expiryDate ?? this.expiryDate,
      note: note ?? this.note,
      zone: zone ?? this.zone,
      x: x ?? this.x,
      y: y ?? this.y,
      zIndex: zIndex ?? this.zIndex,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FridgeItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
