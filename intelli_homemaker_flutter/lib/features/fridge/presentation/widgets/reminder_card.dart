import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../../domain/fridge_item.dart';
import 'food_icon.dart';

class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.item,
    required this.onViewInFridge,
    required this.onEditExpiry,
  });

  final FridgeItem item;
  final VoidCallback onViewInFridge;
  final VoidCallback onEditExpiry;

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  Widget _buildStatusTag() {
    if (item.expiryDate == null) {
      return const SizedBox.shrink();
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(
      item.expiryDate!.year,
      item.expiryDate!.month,
      item.expiryDate!.day,
    );
    final diffDays = expiry.difference(today).inDays;

    String label;
    Color textColor;
    Color bgColor;

    if (diffDays < 0) {
      label = 'Đã hết hạn';
      textColor = AppColors.danger;
      bgColor = const Color(0xFFFDE8E8);
    } else if (diffDays == 0) {
      label = 'Hết hạn hôm nay';
      textColor = AppColors.warning;
      bgColor = const Color(0xFFFEF3E2);
    } else if (diffDays <= 3) {
      label = 'Còn $diffDays ngày';
      textColor = AppColors.warning;
      bgColor = const Color(0xFFFEF3E2);
    } else {
      label = 'Còn $diffDays ngày';
      textColor = AppColors.primary;
      bgColor = AppColors.primaryContainer;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FoodIcon(iconKey: item.iconKey),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _buildStatusTag(),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.quantity != null ? "${item.quantity!.toStringAsFixed(item.quantity! % 1 == 0 ? 0 : 1)} ${item.unitName ?? ''} · " : ""}${item.zone.label} · Hạn ${_formatDate(item.expiryDate ?? DateTime.now())}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (item.note.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Ghi chú: ${item.note.trim()}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.outline, height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onViewInFridge,
                  icon: const Icon(Icons.kitchen_rounded, size: 16),
                  label: const Text('Xem trong tủ'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(120, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: onEditExpiry,
                  icon: const Icon(Icons.calendar_today_rounded, size: 16),
                  label: const Text('Sửa hạn'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(100, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
