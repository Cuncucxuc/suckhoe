class WaterIntakeModel {
  final String id;
  final String profileId;
  final String userId;
  final int amountMl;
  final String drinkType;
  final DateTime loggedAt;
  final DateTime createdAt;

  WaterIntakeModel({
    required this.id,
    required this.profileId,
    required this.userId,
    required this.amountMl,
    this.drinkType = 'water',
    required this.loggedAt,
    required this.createdAt,
  });

  factory WaterIntakeModel.fromMap(Map<String, dynamic> map) {
    return WaterIntakeModel(
      id: map['id'] ?? '',
      profileId: map['profileId'] ?? '',
      userId: map['userId'] ?? '',
      amountMl: map['amountMl']?.toInt() ?? 0,
      drinkType: map['drinkType'] ?? 'water',
      loggedAt: map['loggedAt'] != null
          ? (map['loggedAt'] is DateTime
              ? map['loggedAt']
              : DateTime.tryParse(map['loggedAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is DateTime
              ? map['createdAt']
              : DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'profileId': profileId,
    'userId': userId,
    'amountMl': amountMl,
    'drinkType': drinkType,
    'loggedAt': loggedAt.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };
}
