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
import 'family_group.dart' as _i7t9z3g1;
import 'food_item_instance.dart' as _intjia2q;

abstract class MealPlanEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MealPlanEntry._({
    this.id,
    required this.familyGroupId,
    this.familyGroup,
    this.items,
    this.description,
    this.scheduledAt,
    this.createdAt,
  });

  factory MealPlanEntry({
    _isc.UuidValue? id,
    required _isc.UuidValue familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    List<_intjia2q.FoodItemInstance>? items,
    String? description,
    DateTime? scheduledAt,
    DateTime? createdAt,
  }) = _MealPlanEntryImpl;

  factory MealPlanEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return MealPlanEntry(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      familyGroupId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['familyGroupId'],
      ),
      familyGroup: jsonSerialization['familyGroup'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i7t9z3g1.FamilyGroup>(
              jsonSerialization['familyGroup'],
            ),
      items: jsonSerialization['items'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<List<_intjia2q.FoodItemInstance>>(
              jsonSerialization['items'],
            ),
      description: jsonSerialization['description'] as String?,
      scheduledAt: jsonSerialization['scheduledAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['scheduledAt'],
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

  _isc.UuidValue familyGroupId;

  _i7t9z3g1.FamilyGroup? familyGroup;

  List<_intjia2q.FoodItemInstance>? items;

  String? description;

  DateTime? scheduledAt;

  DateTime? createdAt;

  /// Returns a shallow copy of this [MealPlanEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MealPlanEntry copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    List<_intjia2q.FoodItemInstance>? items,
    String? description,
    DateTime? scheduledAt,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MealPlanEntry',
      if (id != null) 'id': id?.toJson(),
      'familyGroupId': familyGroupId.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJson(),
      if (items != null) 'items': items?.toJson(valueToJson: (v) => v.toJson()),
      if (description != null) 'description': description,
      if (scheduledAt != null) 'scheduledAt': scheduledAt?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MealPlanEntry',
      if (id != null) 'id': id?.toJson(),
      'familyGroupId': familyGroupId.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJsonForProtocol(),
      if (items != null)
        'items': items?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (description != null) 'description': description,
      if (scheduledAt != null) 'scheduledAt': scheduledAt?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MealPlanEntryImpl extends MealPlanEntry {
  _MealPlanEntryImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    List<_intjia2q.FoodItemInstance>? items,
    String? description,
    DateTime? scheduledAt,
    DateTime? createdAt,
  }) : super._(
         id: id,
         familyGroupId: familyGroupId,
         familyGroup: familyGroup,
         items: items,
         description: description,
         scheduledAt: scheduledAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [MealPlanEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MealPlanEntry copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? familyGroupId,
    Object? familyGroup = _Undefined,
    Object? items = _Undefined,
    Object? description = _Undefined,
    Object? scheduledAt = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return MealPlanEntry(
      id: id is _isc.UuidValue? ? id : this.id,
      familyGroupId: familyGroupId ?? this.familyGroupId,
      familyGroup: familyGroup is _i7t9z3g1.FamilyGroup?
          ? familyGroup
          : this.familyGroup?.copyWith(),
      items: items is List<_intjia2q.FoodItemInstance>?
          ? items
          : this.items?.map((e0) => e0.copyWith()).toList(),
      description: description is String? ? description : this.description,
      scheduledAt: scheduledAt is DateTime? ? scheduledAt : this.scheduledAt,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}
