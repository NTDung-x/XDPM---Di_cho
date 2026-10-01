import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../../application/fridge_controller.dart';
import '../../domain/fridge_item.dart';
import '../../domain/fridge_zone.dart';
import 'fridge_cabinet_painter.dart';
import 'fridge_item_card.dart';
import 'fridge_item_sprite.dart';

class FridgeCabinetView extends StatefulWidget {
  const FridgeCabinetView({
    super.key,
    required this.controller,
    required this.onOpenEditSheet,
    this.highlightedItemId,
  });

  final FridgeController controller;
  final ValueChanged<FridgeItem> onOpenEditSheet;
  final String? highlightedItemId;

  @override
  State<FridgeCabinetView> createState() => _FridgeCabinetViewState();
}

class _FridgeCabinetViewState extends State<FridgeCabinetView> {
  static const double _freshRatio = 0.40;
  static const double _produceRatio = 0.32;
  static const double _freezerRatio = 0.28;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 420,
                minHeight: 520,
                maxHeight: 560,
              ),
              child: AspectRatio(
                aspectRatio: 0.72,
                child: CustomPaint(
                  painter: const FridgeCabinetPainter(
                    freshHeightRatio: _freshRatio,
                    produceHeightRatio: _produceRatio,
                    freezerHeightRatio: _freezerRatio,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const inset = 12.0;
                      final innerW = constraints.maxWidth - (inset * 2);
                      final innerH = constraints.maxHeight - (inset * 2);

                      final freshH = innerH * _freshRatio;
                      final produceH = innerH * _produceRatio;
                      final freezerH = innerH * _freezerRatio;

                      return Padding(
                        padding: const EdgeInsets.all(inset),
                        child: Column(
                          children: [
                            _buildZoneTarget(
                              zone: FridgeZone.fresh,
                              width: innerW,
                              height: freshH,
                              title: 'NGĂN MÁT',
                              icon: Icons.kitchen_rounded,
                            ),
                            _buildZoneTarget(
                              zone: FridgeZone.produce,
                              width: innerW,
                              height: produceH,
                              title: 'NGĂN RAU CỦ',
                              icon: Icons.eco_rounded,
                            ),
                            _buildZoneTarget(
                              zone: FridgeZone.freezer,
                              width: innerW,
                              height: freezerH,
                              title: 'NGĂN ĐÔNG',
                              icon: Icons.ac_unit_rounded,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildZoneTarget({
    required FridgeZone zone,
    required double width,
    required double height,
    required String title,
    required IconData icon,
  }) {
    final zoneItems =
        widget.controller.items.where((item) => item.zone == zone).toList()
          ..sort((a, b) => a.zIndex.compareTo(b.zIndex));

    return DragTarget<FridgeItem>(
      onWillAcceptWithDetails: (details) => true,
      onAcceptWithDetails: (details) {
        final renderBox = context.findRenderObject() as RenderBox?;
        if (renderBox != null) {
          // Normalize position within the zone bounds
          final local = details.offset;
          // Approximate relative coordinate inside the target zone
          final normX = (local.dx / width).clamp(0.1, 0.9);
          final normY = 0.45; // balanced vertical alignment in zone shelf

          widget.controller.moveItem(
            itemId: details.data.id,
            zone: zone,
            x: normX,
            y: normY,
          );
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: isHovered
                ? AppColors.primary.withAlpha(20)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isHovered
                ? Border.all(color: AppColors.primary, width: 2)
                : null,
          ),
          child: Stack(
            children: [
              // Zone Header tag
              Positioned(
                top: 8,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withAlpha(210),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.outline, width: 0.8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 12, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Render food sprites inside the zone
              ...zoneItems.map((item) {
                const spriteW = 76.0;
                const spriteH = 68.0;
                final left = (item.x * (width - spriteW)).clamp(
                  6.0,
                  width - spriteW - 6,
                );
                final top = (item.y * (height - spriteH)).clamp(
                  28.0,
                  height - spriteH - 4,
                );

                return Positioned(
                  left: left,
                  top: top,
                  child: FridgeItemSprite(
                    item: item,
                    isHighlighted: widget.highlightedItemId == item.id,
                    onTap: () {
                      showFridgeItemDetailSheet(
                        context: context,
                        item: item,
                        onEdit: () => widget.onOpenEditSheet(item),
                        onMoveZone: (newZone) {
                          widget.controller.moveItem(
                            itemId: item.id,
                            zone: newZone,
                            x: item.x,
                            y: item.y,
                          );
                        },
                      );
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
