import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../../application/fridge_controller.dart';
import '../../domain/food_catalog_item.dart';
import '../../domain/fridge_item.dart';
import '../../domain/fridge_item_draft.dart';
import '../../domain/fridge_zone.dart';
import 'food_icon.dart';

class FridgeItemEditorSheet extends StatefulWidget {
  const FridgeItemEditorSheet({
    super.key,
    required this.controller,
    this.catalogItem,
    this.itemToEdit,
    this.initialZone,
    this.onSaved,
  });

  final FridgeController controller;
  final FoodCatalogItem? catalogItem;
  final FridgeItem? itemToEdit;
  final FridgeZone? initialZone;
  final VoidCallback? onSaved;

  @override
  State<FridgeItemEditorSheet> createState() => _FridgeItemEditorSheetState();
}

class _FridgeItemEditorSheetState extends State<FridgeItemEditorSheet> {
  late final bool _isEditing;
  late final FoodCatalogItem _catalogFood;
  double? _quantity;
  DateTime? _expiryDate;
  late final TextEditingController _noteController;
  late FridgeZone _selectedZone;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.itemToEdit != null;

    if (_isEditing) {
      final item = widget.itemToEdit!;
      _catalogFood = widget.controller.catalogFoods.firstWhere(
        (f) => f.id == item.foodId,
        orElse: () => FoodCatalogItem(
          id: item.foodId,
          name: item.name,
          categoryName: 'Thực phẩm',
          unitName: item.unitName,
          tracksQuantity: item.quantity != null,
          iconKey: item.iconKey,
        ),
      );
      _quantity = item.quantity;
      _expiryDate = item.expiryDate;
      _noteController = TextEditingController(text: item.note);
      _selectedZone = item.zone;
    } else {
      _catalogFood = widget.catalogItem!;
      _quantity = _catalogFood.tracksQuantity ? 1.0 : null;
      _expiryDate = DateTime.now().add(const Duration(days: 3));
      _noteController = TextEditingController();
      _selectedZone = widget.initialZone ?? FridgeZone.fresh;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _expiryDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 3)),
    );
    if (picked != null) {
      setState(() {
        _expiryDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _save() async {
    if (_catalogFood.tracksQuantity && (_quantity == null || _quantity! <= 0)) {
      setState(() {
        _errorMessage = 'Vui lòng nhập số lượng hợp lệ lớn hơn 0.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      if (_isEditing) {
        final current = widget.itemToEdit!;
        final updated = current.copyWith(
          quantity: _quantity,
          expiryDate: _expiryDate,
          note: _noteController.text.trim(),
        );
        await widget.controller.updateItem(updated);
        if (mounted) {
          Navigator.pop(context);
          widget.onSaved?.call();
        }
      } else {
        final draft = FridgeItemDraft(
          foodId: _catalogFood.id,
          quantity: _quantity,
          expiryDate: _expiryDate,
          note: _noteController.text.trim(),
          zone: _selectedZone,
          x: 0.5,
          y: 0.5,
        );
        final success = await widget.controller.addItem(draft);
        if (!success) {
          setState(() {
            _errorMessage =
                'Thực phẩm này đã có trong tủ lạnh. Hãy cập nhật mục hiện có thay vì tạo bản sao.';
          });
          return;
        }
        if (mounted) {
          Navigator.pop(context);
          widget.onSaved?.call();
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Lỗi lưu thông tin: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Chưa chọn ngày';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Header
              Row(
                children: [
                  FoodIcon(
                    iconKey: _catalogFood.iconKey,
                    size: 28,
                    containerSize: 48,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEditing
                              ? 'Sửa ${_catalogFood.name}'
                              : 'Thêm ${_catalogFood.name}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${_catalogFood.categoryName}${_catalogFood.unitName != null ? ' · ${_catalogFood.unitName}' : ''}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: AppColors.outline),
              const SizedBox(height: 14),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE8E8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.danger.withAlpha(100)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.danger,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Quantity Field (only if tracksQuantity is true)
              if (_catalogFood.tracksQuantity) ...[
                const Text(
                  'Số lượng',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: (_quantity ?? 1) > 1
                          ? () {
                              setState(() {
                                _quantity = (_quantity ?? 1) - 1;
                              });
                            }
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Text(
                        '${_quantity?.toStringAsFixed(_quantity! % 1 == 0 ? 0 : 1) ?? "1"} ${_catalogFood.unitName ?? ""}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton.filledTonal(
                      onPressed: () {
                        setState(() {
                          _quantity = (_quantity ?? 1) + 1;
                        });
                      },
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
              ],

              // Expiry Date Field
              const Text(
                'Ngày hết hạn',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _formatDate(_expiryDate),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: _expiryDate != null
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      if (_expiryDate != null)
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.clear_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () {
                            setState(() {
                              _expiryDate = null;
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Zone Selection (only for new item add)
              if (!_isEditing) ...[
                const Text(
                  'Vị trí trong tủ lạnh',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: FridgeZone.values.map((zone) {
                    final isSel = _selectedZone == zone;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(
                            zone.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSel
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedZone = zone;
                              });
                            }
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
              ],

              // Note Field
              const Text(
                'Ghi chú',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Thêm ghi chú… (ví dụ: dùng cho bữa sáng)',
                ),
              ),
              const SizedBox(height: 24),

              // Save CTA Button
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isEditing ? 'Lưu thay đổi' : 'Lưu vào tủ lạnh',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
