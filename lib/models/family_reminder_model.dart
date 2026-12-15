class FamilyReminderModel {
  final String id;
  final String familyId;
  final String fromUid;
  final String fromName;
  final String toUid;
  final String type;
  final String message;
  final bool isDone;
  final DateTime createdAt;
  final DateTime? completedAt;

  const FamilyReminderModel({
    required this.id,
    required this.familyId,
    required this.fromUid,
    required this.fromName,
    required this.toUid,
    required this.type,
    required this.message,
    this.isDone = false,
    required this.createdAt,
    this.completedAt,
  });

  bool get isWater => type == 'water';
  bool get isMedicine => type == 'medicine';

  String get typeLabel {
    switch (type) {
      case 'water':
        return 'Nhắc uống nước';
      case 'medicine':
        return 'Nhắc uống thuốc';
      default:
        return 'Lời nhắc sức khỏe';
    }
  }

  FamilyReminderModel copyWith({
    bool? isDone,
    DateTime? completedAt,
  }) {
    return FamilyReminderModel(
      id: id,
      familyId: familyId,
      fromUid: fromUid,
      fromName: fromName,
      toUid: toUid,
      type: type,
      message: message,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'familyId': familyId,
        'fromUid': fromUid,
        'fromName': fromName,
        'toUid': toUid,
        'type': type,
        'message': message,
        'isDone': isDone,
        'createdAt': createdAt.toIso8601String(),
        if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
      };

  factory FamilyReminderModel.fromMap(Map<String, dynamic> map) {
    return FamilyReminderModel(
      id: map['id'] ?? '',
      familyId: map['familyId'] ?? '',
      fromUid: map['fromUid'] ?? '',
      fromName: map['fromName'] ?? 'Phụ huynh',
      toUid: map['toUid'] ?? '',
      type: map['type'] ?? 'other',
      message: map['message'] ?? '',
      isDone: map['isDone'] == true,
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      completedAt: map['completedAt'] != null
          ? DateTime.tryParse(map['completedAt'].toString())
          : null,
    );
  }
}
