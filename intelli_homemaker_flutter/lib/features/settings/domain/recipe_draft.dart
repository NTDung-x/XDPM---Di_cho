import 'dart:typed_data';

class RecipeDraft {
  const RecipeDraft({
    required this.name,
    required this.mealType,
    this.imageAsset,
    this.imageBytes,
    this.removeImage = false,
    this.prepTimeMinutes,
    this.servings,
    this.lastUsed,
    this.shareWithFamily = false,
    this.isPublic = false,
    this.ingredients = const [],
    this.instructions = const [],
  });

  final String name;
  final String mealType;
  final String? imageAsset;
  final Uint8List? imageBytes;
  final bool removeImage;
  final int? prepTimeMinutes;
  final int? servings;
  final String? lastUsed;
  final bool shareWithFamily;
  final bool isPublic;
  final List<String> ingredients;
  final List<String> instructions;

  void validate() {
    if (name.trim().isEmpty) {
      throw ArgumentError('Recipe name must not be empty');
    }
  }

  RecipeDraft normalized() {
    validate();
    return RecipeDraft(
      name: name.trim(),
      mealType: mealType.trim().isEmpty ? 'Dinner' : mealType.trim(),
      imageAsset: imageAsset,
      imageBytes: imageBytes,
      removeImage: removeImage,
      prepTimeMinutes: prepTimeMinutes,
      servings: servings,
      lastUsed: lastUsed,
      shareWithFamily: shareWithFamily,
      isPublic: isPublic,
      ingredients: ingredients
          .map((i) => i.trim())
          .where((i) => i.isNotEmpty)
          .toList(),
      instructions: instructions
          .map((i) => i.trim())
          .where((i) => i.isNotEmpty)
          .toList(),
    );
  }
}
