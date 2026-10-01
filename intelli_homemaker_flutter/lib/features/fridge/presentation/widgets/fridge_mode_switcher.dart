import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../../domain/fridge_view_mode.dart';

class FridgeModeSwitcher extends StatelessWidget {
  const FridgeModeSwitcher({
    super.key,
    required this.selectedMode,
    required this.onModeChanged,
  });

  final FridgeViewMode selectedMode;
  final ValueChanged<FridgeViewMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: FridgeViewMode.values.map((mode) {
          final isSelected = mode == selectedMode;
          return Expanded(
            child: Semantics(
              selected: isSelected,
              button: true,
              label: 'Chế độ ${mode.label}',
              child: InkWell(
                onTap: () => onModeChanged(mode),
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Colors.black.withAlpha(15),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        mode == FridgeViewMode.list
                            ? Icons.format_list_bulleted_rounded
                            : Icons.view_in_ar_rounded,
                        size: 18,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        mode.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
