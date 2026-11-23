class FamilyGroupMember {
  const FamilyGroupMember({
    required this.id,
    required this.groupId,
    required this.appUserId,
    this.name,
    this.isLeader = false,
    this.joinedAt,
  });

  final String id;
  final String groupId;
  final int appUserId;
  final String? name;
  final bool isLeader;
  final DateTime? joinedAt;

  String get displayName =>
      name ??
      (isLeader ? 'Trưởng nhóm (#$appUserId)' : 'Thành viên (#$appUserId)');

  FamilyGroupMember copyWith({
    String? id,
    String? groupId,
    int? appUserId,
    String? name,
    bool? isLeader,
    DateTime? joinedAt,
  }) {
    return FamilyGroupMember(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      appUserId: appUserId ?? this.appUserId,
      name: name ?? this.name,
      isLeader: isLeader ?? this.isLeader,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FamilyGroupMember &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
