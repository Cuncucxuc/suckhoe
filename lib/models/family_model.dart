class FamilyMemberModel {
  final String uid;
  final String fullName;
  final String email;
  final String role;
  final DateTime joinedAt;

  const FamilyMemberModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.joinedAt,
  });

  bool get isParent => role == 'parent';

  String get roleLabel => isParent ? 'Phụ huynh' : 'Con cái';

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'fullName': fullName,
        'email': email,
        'role': role,
        'joinedAt': joinedAt.toIso8601String(),
      };

  factory FamilyMemberModel.fromMap(Map<String, dynamic> map) {
    return FamilyMemberModel(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'child',
      joinedAt: DateTime.tryParse(map['joinedAt'] ?? '') ?? DateTime.now(),
    );
  }
}

class FamilyModel {
  final String id;
  final String name;
  final String inviteCode;
  final String ownerId;
  final List<String> memberIds;
  final List<FamilyMemberModel> members;
  final DateTime createdAt;

  const FamilyModel({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.ownerId,
    required this.memberIds,
    required this.members,
    required this.createdAt,
  });

  FamilyMemberModel? memberByUid(String uid) {
    for (final m in members) {
      if (m.uid == uid) return m;
    }
    return null;
  }

  bool isParent(String uid) => ownerId == uid || (memberByUid(uid)?.isParent ?? false);

  FamilyModel copyWith({
    String? name,
    String? inviteCode,
    String? ownerId,
    List<String>? memberIds,
    List<FamilyMemberModel>? members,
  }) {
    return FamilyModel(
      id: id,
      name: name ?? this.name,
      inviteCode: inviteCode ?? this.inviteCode,
      ownerId: ownerId ?? this.ownerId,
      memberIds: memberIds ?? this.memberIds,
      members: members ?? this.members,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'inviteCode': inviteCode,
        'ownerId': ownerId,
        'memberIds': memberIds,
        'members': members.map((m) => m.toMap()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory FamilyModel.fromMap(Map<String, dynamic> map) {
    final rawMembers = map['members'] as List? ?? [];
    final rawIds = map['memberIds'] as List? ?? [];
    return FamilyModel(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Gia đình',
      inviteCode: map['inviteCode'] ?? '',
      ownerId: map['ownerId'] ?? '',
      memberIds: rawIds.map((e) => e.toString()).toList(),
      members: rawMembers
          .map((e) => FamilyMemberModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
