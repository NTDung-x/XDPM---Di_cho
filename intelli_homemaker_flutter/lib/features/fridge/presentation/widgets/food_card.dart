import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../../domain/food_catalog_item.dart';
import '../../domain/fridge_item.dart';
import 'food_icon.dart';

class FoodCard extends StatelessWidget {
  const FoodCard({
    super.key,
    required this.item,
    this.catalogItem,
    required this.onTap,
    this.onLongPress,
  });

  final FridgeItem item;
  final FoodCatalogItem? catalogItem;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final category = catalogItem?.categoryName;

    Color bgColor;

    switch (category) {
      case 'Vegetables':
      case 'Rau củ':
        bgColor = AppColors.primaryContainer;
        break;
      case 'Meat':
      case 'Thịt tươi sống':
        bgColor = const Color(0xFFFEE2E2);
        break;
      case 'Dairy':
      case 'Sữa & Bơ sữa':
        bgColor = const Color(0xFFE0F2FE);
        break;
      case 'Trứng & Gia cầm':
        bgColor = const Color(0xFFFEF3C7);
        break;
      case 'Đồ uống & Đông lạnh':
        bgColor = const Color(0xFFE0E7FF);
        break;
      default:
        bgColor = const Color(0xFFF5F5F4);
    }

    final int? daysUntil;
    if (item.expiryDate == null) {
      daysUntil = null;
    } else {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final expiration = DateTime(
        item.expiryDate!.year,
        item.expiryDate!.month,
        item.expiryDate!.day,
      );
      daysUntil = expiration.difference(today).inDays;
    }

    String tagText;
    Color tagBgColor;
    Color tagColor;

    if (daysUntil == null) {
      tagText = 'Chưa có hạn';
      tagBgColor = AppColors.surfaceVariant;
      tagColor = AppColors.textSecondary;
    } else if (daysUntil < 0) {
      tagText = 'Đã hết hạn';
      tagBgColor = const Color(0xFFFEE2E2);
      tagColor = AppColors.danger;
    } else if (daysUntil == 0) {
      tagText = 'Hôm nay';
      tagBgColor = const Color(0xFFFEF3E2);
      tagColor = AppColors.warning;
    } else if (daysUntil <= 3) {
      tagText = 'Còn $daysUntil ngày';
      tagBgColor = const Color(0xFFFEF3E2);
      tagColor = AppColors.warning;
    } else {
      tagText = 'Tươi · $daysUntil ngày';
      tagBgColor = AppColors.primaryContainer;
      tagColor = AppColors.primary;
    }

    String quantityText = '';
    if (item.quantity != null) {
      final qtyFormatted = item.quantity! % 1 == 0
          ? item.quantity!.toInt().toString()
          : item.quantity!.toStringAsFixed(1);
      quantityText = '$qtyFormatted ${item.unitName ?? ''}'.trim();
    } else if (item.unitName != null && item.unitName!.isNotEmpty) {
      quantityText = item.unitName!;
    } else {
      quantityText = 'Không định lượng';
    }

    return Semantics(
      button: true,
      label: 'Thực phẩm ${item.name}',
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress ?? onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 80,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: FoodIcon(
                      iconKey: item.iconKey,
                      foodId: item.foodId,
                      size: 32,
                      containerSize: 48,
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  quantityText,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: tagBgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: tagColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          tagText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: tagColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
