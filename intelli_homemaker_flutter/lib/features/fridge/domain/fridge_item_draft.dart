import 'package:flutter/foundation.dart';
import 'fridge_zone.dart';

@immutable
class FridgeItemDraft {
  const FridgeItemDraft({
    required this.foodId,
    this.quantity,
    this.expiryDate,
    this.note = '',
    required this.zone,
    this.x = 0.5,
    this.y = 0.5,
    this.zIndex = 0,
  });

  final String foodId;
  final double? quantity;
  final DateTime? expiryDate;
  final String note;
  final FridgeZone zone;
  final double x;
  final double y;
  final int zIndex;
}
