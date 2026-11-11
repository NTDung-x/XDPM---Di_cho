import 'package:flutter/foundation.dart';

@immutable
class FridgeItemDraft {
  const FridgeItemDraft({
    required this.foodId,
    this.quantity,
    this.expiryDate,
    this.note = '',
  });

  final String foodId;
  final double? quantity;
  final DateTime? expiryDate;
  final String note;
}
