import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';

class FoodIcon extends StatelessWidget {
  const FoodIcon({
    super.key,
    required this.iconKey,
    this.size = 28,
    this.containerSize = 48,
    this.backgroundColor,
  });

  final String iconKey;
  final double size;
  final double containerSize;
  final Color? backgroundColor;

  IconData _getIconData() {
    switch (iconKey.toLowerCase()) {
      case 'milk':
        return Icons.local_drink_rounded;
      case 'egg':
        return Icons.egg_rounded;
      case 'tomato':
        return Icons.spa_rounded;
      case 'cabbage':
        return Icons.grass_rounded;
      case 'carrot':
        return Icons.eco_rounded;
      case 'ice':
        return Icons.ac_unit_rounded;
      case 'chicken':
        return Icons.restaurant_rounded;
      default:
        return Icons.inventory_2_rounded;
    }
  }

  Color _getIconColor() {
    switch (iconKey.toLowerCase()) {
      case 'milk':
        return const Color(0xFF1976D2);
      case 'egg':
        return const Color(0xFFE65100);
      case 'tomato':
        return const Color(0xFFD32F2F);
      case 'cabbage':
        return const Color(0xFF2E7D32);
      case 'carrot':
        return const Color(0xFFF57C00);
      case 'ice':
        return const Color(0xFF0288D1);
      case 'chicken':
        return const Color(0xFF8D6E63);
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: containerSize,
      height: containerSize,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.primaryContainer.withAlpha(128),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Icon(
          _getIconData(),
          size: size,
          color: _getIconColor(),
        ),
      ),
    );
  }
}
