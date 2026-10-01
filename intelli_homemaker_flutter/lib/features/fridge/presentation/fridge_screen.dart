import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../application/fridge_controller.dart';
import '../domain/food_catalog_item.dart';
import '../domain/fridge_item.dart';
import '../domain/fridge_view_mode.dart';
import 'widgets/catalog_food_picker_sheet.dart';
import 'widgets/fridge_2_5d_view.dart';
import 'widgets/fridge_item_card.dart';
import 'widgets/fridge_item_editor_sheet.dart';
import 'widgets/fridge_mode_switcher.dart';
import 'widgets/fridge_search_dropbar.dart';

class FridgeScreen extends StatefulWidget {
  const FridgeScreen({
    super.key,
    required this.controller,
    this.onOpenAddSheet,
    this.onOpenEditSheet,
  });

  final FridgeController controller;
  final VoidCallback? onOpenAddSheet;
  final ValueChanged<FridgeItem>? onOpenEditSheet;

  @override
  State<FridgeScreen> createState() => _FridgeScreenState();
}

class _FridgeScreenState extends State<FridgeScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _highlightedItemId;
  Timer? _highlightTimer;

  @override
  void dispose() {
    _scrollController.dispose();
    _highlightTimer?.cancel();
    super.dispose();
  }

  List<FridgeItem> _getSortedList(List<FridgeItem> items) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final sorted = List<FridgeItem>.from(items);
    sorted.sort((a, b) {
      int getPriority(FridgeItem item) {
        if (item.expiryDate == null) return 4;
        final exp = DateTime(
          item.expiryDate!.year,
          item.expiryDate!.month,
          item.expiryDate!.day,
        );
        final diff = exp.difference(today).inDays;
        if (diff < 0) return 0; // expired
        if (diff == 0) return 1; // today
        if (diff <= 3) return 2; // soon
        return 3; // later
      }

      final pA = getPriority(a);
      final pB = getPriority(b);
      if (pA != pB) return pA.compareTo(pB);

      if (a.expiryDate != null && b.expiryDate != null) {
        final dateCmp = a.expiryDate!.compareTo(b.expiryDate!);
        if (dateCmp != 0) return dateCmp;
      }

      return a.name.compareTo(b.name);
    });

    return sorted;
  }

  void _openAddFlow() {
    if (widget.onOpenAddSheet != null) {
      widget.onOpenAddSheet!();
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return CatalogFoodPickerSheet(
          controller: widget.controller,
          onSelectFood: (FoodCatalogItem food) {
            Navigator.pop(context);
            _openEditorSheet(catalogItem: food);
          },
          onSelectExistingItemForEdit: (FridgeItem existing) {
            Navigator.pop(context);
            _openEditorSheet(itemToEdit: existing);
          },
        );
      },
    );
  }

  void _openEditorSheet({
    FoodCatalogItem? catalogItem,
    FridgeItem? itemToEdit,
  }) {
    if (widget.onOpenEditSheet != null && itemToEdit != null) {
      widget.onOpenEditSheet!(itemToEdit);
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return FridgeItemEditorSheet(
          controller: widget.controller,
          catalogItem: catalogItem,
          itemToEdit: itemToEdit,
        );
      },
    );
  }

  void _scrollToItem(FridgeItem item) {
    if (widget.controller.selectedMode == FridgeViewMode.list) {
      showFridgeItemDetailSheet(
        context: context,
        item: item,
        onEdit: () {
          _openEditorSheet(itemToEdit: item);
        },
      );
    } else {
      // In 2.5D mode, highlight item briefly
      setState(() {
        _highlightedItemId = item.id;
      });
      _highlightTimer?.cancel();
      _highlightTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _highlightedItemId = null;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final items = widget.controller.filteredItems;
        final sortedItems = _getSortedList(items);
        final totalCount = widget.controller.items.length;
        final attentionCount = widget.controller.attentionCount;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Tủ lạnh'),
            actions: [
              IconButton(
                icon: Badge(
                  isLabelVisible: attentionCount > 0,
                  label: Text('$attentionCount'),
                  backgroundColor: AppColors.danger,
                  child: const Icon(Icons.notifications_outlined),
                ),
                tooltip: 'Nhắc nhở',
                onPressed: () {},
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primaryContainer,
                child: Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: Column(
            children: [
              // Header section: Inventory count summary & Mode switcher
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$totalCount loại thực phẩm · $attentionCount sắp hết hạn',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FridgeModeSwitcher(
                      selectedMode: widget.controller.selectedMode,
                      onModeChanged: widget.controller.setMode,
                    ),
                    const SizedBox(height: 12),
                    FridgeSearchDropbar(
                      query: widget.controller.searchQuery,
                      onQueryChanged: widget.controller.setSearchQuery,
                      items: widget.controller.items,
                      onItemSelected: _scrollToItem,
                      onAddFromCatalog: _openAddFlow,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              // Body mode switcher view
              Expanded(
                child: widget.controller.selectedMode == FridgeViewMode.list
                    ? _buildListView(sortedItems)
                    : FridgeCabinetView(
                        controller: widget.controller,
                        highlightedItemId: _highlightedItemId,
                        onOpenEditSheet: (item) {
                          _openEditorSheet(itemToEdit: item);
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton:
              widget.controller.selectedMode == FridgeViewMode.list
              ? FloatingActionButton.extended(
                  onPressed: _openAddFlow,
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Thêm thực phẩm',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _buildListView(List<FridgeItem> sortedItems) {
    if (widget.controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (sortedItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.kitchen_outlined,
                size: 64,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              const Text(
                'Tủ lạnh chưa có thực phẩm',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Hãy thêm thực phẩm có sẵn trong danh mục admin để theo dõi.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _openAddFlow,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Thêm thực phẩm'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(180, 44),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: sortedItems.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = sortedItems[index];
        return FridgeItemCard(
          item: item,
          onTap: () {
            showFridgeItemDetailSheet(
              context: context,
              item: item,
              onEdit: () {
                _openEditorSheet(itemToEdit: item);
              },
            );
          },
        );
      },
    );
  }
}
