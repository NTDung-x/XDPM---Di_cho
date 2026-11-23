/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:intelli_homemaker_client/src/protocol/protocol.dart'
    as _ihwr3b3k;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'food_item_instance.dart' as _intjia2q;
import 'meal_recipe_step.dart' as _i19tcbi3;

abstract class MealRecipe
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MealRecipe._({
    this.id,
    required this.ingredients,
    required this.step,
    this.createdAt,
  });

  factory MealRecipe({
    _isc.UuidValue? id,
    required List<_intjia2q.FoodItemInstance> ingredients,
    required List<_i19tcbi3.MealRecipeStep> step,
    DateTime? createdAt,
  }) = _MealRecipeImpl;

  factory MealRecipe.fromJson(Map<String, dynamic> jsonSerialization) {
    return MealRecipe(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      ingredients: _ihwr3b3k.Protocol()
          .deserialize<List<_intjia2q.FoodItemInstance>>(
            jsonSerialization['ingredients'],
          ),
      step: _ihwr3b3k.Protocol().deserialize<List<_i19tcbi3.MealRecipeStep>>(
        jsonSerialization['step'],
      ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  List<_intjia2q.FoodItemInstance> ingredients;

  List<_i19tcbi3.MealRecipeStep> step;

  DateTime? createdAt;

  /// Returns a shallow copy of this [MealRecipe]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MealRecipe copyWith({
    _isc.UuidValue? id,
    List<_intjia2q.FoodItemInstance>? ingredients,
    List<_i19tcbi3.MealRecipeStep>? step,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MealRecipe',
      if (id != null) 'id': id?.toJson(),
      'ingredients': ingredients.toJson(valueToJson: (v) => v.toJson()),
      'step': step.toJson(valueToJson: (v) => v.toJson()),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MealRecipe',
      if (id != null) 'id': id?.toJson(),
      'ingredients': ingredients.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'step': step.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MealRecipeImpl extends MealRecipe {
  _MealRecipeImpl({
    _isc.UuidValue? id,
    required List<_intjia2q.FoodItemInstance> ingredients,
    required List<_i19tcbi3.MealRecipeStep> step,
    DateTime? createdAt,
  }) : super._(
         id: id,
         ingredients: ingredients,
         step: step,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [MealRecipe]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MealRecipe copyWith({
    Object? id = _Undefined,
    List<_intjia2q.FoodItemInstance>? ingredients,
    List<_i19tcbi3.MealRecipeStep>? step,
    Object? createdAt = _Undefined,
  }) {
    return MealRecipe(
      id: id is _isc.UuidValue? ? id : this.id,
      ingredients:
          ingredients ?? this.ingredients.map((e0) => e0.copyWith()).toList(),
      step: step ?? this.step.map((e0) => e0.copyWith()).toList(),
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}
