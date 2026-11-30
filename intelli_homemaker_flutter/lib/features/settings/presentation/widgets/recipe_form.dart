import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/utils/app_image_cache.dart';
import '../../../../shared/utils/app_image_picker.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_draft.dart';

class RecipeForm extends StatefulWidget {
  const RecipeForm({
    super.key,
    this.initialRecipe,
    required this.onClose,
    required this.onSave,
  });

  final Recipe? initialRecipe;
  final VoidCallback onClose;
  final Future<void> Function(RecipeDraft draft) onSave;

  @override
  State<RecipeForm> createState() => _RecipeFormState();
}

class _RecipeFormState extends State<RecipeForm> {
  late TextEditingController _nameController;
  late TextEditingController _ingredientsController;
  late TextEditingController _instructionsController;
  late TextEditingController _prepTimeController;
  late String _mealType;
  bool _shareWithFamily = false;
  bool _isPublic = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  Uint8List? _imageBytes;
  bool _imageChanged = false;
  bool _removeImage = false;

  final List<String> _mealTypes = [
    'Bữa sáng',
    'Bữa trưa',
    'Bữa tối',
    'Ăn vặt',
  ];

  static String _normalizeMealTypeLabel(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'breakfast':
      case 'bữa sáng':
        return 'Bữa sáng';
      case 'lunch':
      case 'bữa trưa':
        return 'Bữa trưa';
      case 'dinner':
      case 'bữa tối':
        return 'Bữa tối';
      case 'snack':
      case 'ăn vặt':
        return 'Ăn vặt';
      default:
        final trimmed = raw?.trim();
        return (trimmed == null || trimmed.isEmpty) ? 'Bữa tối' : trimmed;
    }
  }

  @override
  void initState() {
    super.initState();
    final recipe = widget.initialRecipe;
    _nameController = TextEditingController(text: recipe?.name ?? '');
    _ingredientsController = TextEditingController(
      text: recipe?.ingredients.join('\n') ?? '',
    );
    _instructionsController = TextEditingController(
      text: recipe?.instructions.join('\n') ?? '',
    );
    _prepTimeController = TextEditingController(
      text: recipe?.prepTimeMinutes != null
          ? recipe!.prepTimeMinutes.toString()
          : '20',
    );
    _mealType = _normalizeMealTypeLabel(recipe?.mealType);
    if (!_mealTypes.contains(_mealType)) {
      _mealTypes.insert(0, _mealType);
    }
    _shareWithFamily = recipe?.familyGroupId != null;
    _isPublic = recipe?.isPublic ?? false;

    if (recipe != null) {
      AppImageCache.getMealRecipeImage(recipe.id).then((bytes) {
        if (bytes != null && mounted && !_imageChanged) {
          setState(() {
            _imageBytes = bytes;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ingredientsController.dispose();
    _instructionsController.dispose();
    _prepTimeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = 'Vui lòng nhập tên công thức');
      return;
    }

    final prepTime = int.tryParse(_prepTimeController.text.trim());

    final ingredients = _ingredientsController.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final instructions = _instructionsController.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final draft = RecipeDraft(
        name: name,
        mealType: _mealType,
        prepTimeMinutes: prepTime,
        ingredients: ingredients,
        instructions: instructions,
        imageAsset: widget.initialRecipe?.imageAsset,
        imageBytes: _imageChanged && !_removeImage ? _imageBytes : null,
        removeImage: _removeImage,
        lastUsed: widget.initialRecipe?.lastUsed ?? 'Vừa lưu',
        shareWithFamily: _shareWithFamily,
        isPublic: _isPublic,
      );
      await widget.onSave(draft);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = 'Không thể lưu công thức: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUpdate = widget.initialRecipe != null;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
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
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isUpdate ? 'Sửa công thức' : 'Thêm công thức',
                    style: const TextStyle(
                      fontSize: 21.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceVariant,
                    ),
                  ),
                ],
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.dangerContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 18,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const Text(
                'Tên công thức',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Ví dụ: Lemon risotto',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Ảnh món ăn',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final bytes = await showImagePickerDialog(
                    context,
                    title: 'Chọn ảnh món ăn',
                  );
                  if (bytes != null && mounted) {
                    setState(() {
                      _imageBytes = bytes;
                      _imageChanged = true;
                      _removeImage = false;
                    });
                  }
                },
                child: _imageBytes != null
                    ? Stack(
                        alignment: Alignment.topRight,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.memory(
                              _imageBytes!,
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                iconSize: 18,
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _imageBytes = null;
                                    _imageChanged = true;
                                    _removeImage = true;
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      )
                    : Container(
                        height: 90,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer.withValues(
                            alpha: 0.3,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              color: AppColors.primary,
                              size: 28,
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Tải ảnh món ăn lên',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Loại bữa ăn',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _mealType,
                          items: _mealTypes
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _mealType = val);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Thời gian (phút)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _prepTimeController,
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Nguyên liệu (mỗi dòng một mục)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _ingredientsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Gạo arborio\nChanh vàng\nPhô mai',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Các bước thực hiện (mỗi dòng một bước)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _instructionsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Đảo gạo trên chảo\nThêm nước dùng\nTrộn phô mai',
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: Colors.transparent,
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Chia sẻ với gia đình'),
                      subtitle: const Text(
                        'Thành viên trong nhóm gia đình hiện tại đều xem được',
                      ),
                      value: _shareWithFamily,
                      activeTrackColor: AppColors.primary,
                      onChanged: (value) =>
                          setState(() => _shareWithFamily = value),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Công khai cho cộng đồng'),
                      subtitle: const Text(
                        'Hiển thị trong mục Khám phá công thức',
                      ),
                      value: _isPublic,
                      activeTrackColor: AppColors.primary,
                      onChanged: (value) => setState(() => _isPublic = value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : Text(isUpdate ? 'Lưu thay đổi' : 'Lưu công thức'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
