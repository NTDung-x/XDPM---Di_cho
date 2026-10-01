import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../../domain/fridge_item.dart';
import 'food_icon.dart';

class FridgeItemSprite extends StatelessWidget {
  const FridgeItemSprite({
    super.key,
    required this.item,
    required this.onTap,
    this.isHighlighted = false,
  });

  final FridgeItem item;
  final VoidCallback onTap;
  final bool isHighlighted;

  Widget _buildContent({bool isFeedback = false}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    Color? statusDotColor;

    if (item.expiryDate != null) {
      final exp = DateTime(
        item.expiryDate!.year,
        item.expiryDate!.month,
        item.expiryDate!.day,
      );
      final diff = exp.difference(today).inDays;
      if (diff < 0) {
        statusDotColor = AppColors.danger;
      } else if (diff <= 3) {
        statusDotColor = AppColors.warning;
      }
    }

    return Material(
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isFeedback
                      ? [
                          BoxShadow(
                            color: Colors.black.withAlpha(50),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : isHighlighted
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withAlpha(120),
                            blurRadius: 10,
                            spreadRadius: 3,
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withAlpha(15),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                  border: isHighlighted
                      ? Border.all(color: AppColors.primary, width: 2)
                      : null,
                ),
                child: FoodIcon(
                  iconKey: item.iconKey,
                  size: isFeedback ? 36 : 28,
                  containerSize: isFeedback ? 56 : 46,
                  backgroundColor: AppColors.surface,
                ),
              ),
              if (statusDotColor != null)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: statusDotColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surface.withAlpha(230),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.outline, width: 0.8),
            ),
            constraints: const BoxConstraints(maxWidth: 80),
            child: Text(
              item.quantity != null
                  ? '${item.name} (${item.quantity!.toStringAsFixed(item.quantity! % 1 == 0 ? 0 : 1)})'
                  : item.name,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Vật phẩm ${item.name} tại ${item.zone.label}',
      child: LongPressDraggable<FridgeItem>(
        data: item,
        delay: const Duration(milliseconds: 250),
        feedback: Transform.scale(
          scale: 1.1,
          child: _buildContent(isFeedback: true),
        ),
        childWhenDragging: Opacity(
          opacity: 0.25,
          child: _buildContent(),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: _buildContent(),
        ),
      ),
    );
  }
}
