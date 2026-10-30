import 'package:flutter/foundation.dart';

import '../domain/family_space.dart';

class FamilySpacesController extends ChangeNotifier {
  FamilySpacesController({List<FamilySpace>? initialSpaces})
    : _spaces = List<FamilySpace>.of(
        initialSpaces != null && initialSpaces.isNotEmpty
            ? initialSpaces
            : _demoSpaces,
      ) {
    _selectedId = _spaces.first.id;
  }

  static const List<FamilySpace> _demoSpaces = [
    FamilySpace(id: 'family_home', name: 'Gia đình Minh Châu'),
    FamilySpace(id: 'family_grandparents', name: 'Nhà ông bà'),
  ];

  final List<FamilySpace> _spaces;
  late String _selectedId;
  int _nextId = 1;

  List<FamilySpace> get spaces => List.unmodifiable(_spaces);

  FamilySpace get selectedSpace => _spaces.firstWhere(
    (space) => space.id == _selectedId,
    orElse: () => _spaces.first,
  );

  void select(String id) {
    if (!_spaces.any((space) => space.id == id)) return;
    _selectedId = id;
    notifyListeners();
  }

  FamilySpace add(String name) {
    final family = FamilySpace(id: 'family_demo_${_nextId++}', name: name);
    _spaces.add(family);
    _selectedId = family.id;
    notifyListeners();
    return family;
  }
}
