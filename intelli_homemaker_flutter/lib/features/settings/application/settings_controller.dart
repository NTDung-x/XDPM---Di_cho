import 'package:flutter/foundation.dart';
import '../data/settings_repository.dart';
import '../domain/family_member.dart';
import '../domain/family_member_draft.dart';
import '../domain/profile.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({required SettingsRepository repository})
    : _repository = repository;

  final SettingsRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;
  Profile? _profile;
  List<FamilyMember> _familyMembers = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Profile? get profile => _profile;
  List<FamilyMember> get familyMembers => List.unmodifiable(_familyMembers);

  FamilyMember? get currentUser {
    for (final member in _familyMembers) {
      if (member.isCurrentUser) return member;
    }
    return null;
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.getProfile();
      _familyMembers = await _repository.getFamilyMembers();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Không thể tải thông tin cài đặt: $e';
      _profile = null;
      _familyMembers = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => load();

  Future<FamilyMember> addMember(FamilyMemberDraft draft) async {
    draft.validate();
    try {
      final created = await _repository.addFamilyMember(draft);
      _familyMembers = [..._familyMembers, created];
      notifyListeners();
      return created;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<FamilyMember> updateMember(FamilyMember member) async {
    try {
      final updated = await _repository.updateFamilyMember(member);
      final index = _familyMembers.indexWhere((m) => m.id == updated.id);
      if (index != -1) {
        final list = List<FamilyMember>.from(_familyMembers);
        list[index] = updated;
        _familyMembers = list;
        notifyListeners();
      }
      return updated;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeMember(String memberId) async {
    final target = _familyMembers.firstWhere(
      (m) => m.id == memberId,
      orElse: () => throw StateError('Member not found'),
    );

    if (target.isCurrentUser) {
      throw ArgumentError('Cannot remove current user');
    }

    try {
      await _repository.removeFamilyMember(memberId);
      _familyMembers = _familyMembers.where((m) => m.id != memberId).toList();
      notifyListeners();
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }
}
