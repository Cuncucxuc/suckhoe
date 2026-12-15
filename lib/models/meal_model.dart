class MealModel {
  final String id;
  final String profileId;
  final String userId;
  final String name;
  final String mealType;
  final double? calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final String? notes;
  final DateTime eatenAt;
  final DateTime createdAt;

  MealModel({
    required this.id,
    required this.profileId,
    required this.userId,
    required this.name,
    required this.mealType,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.notes,
    required this.eatenAt,
    required this.createdAt,
  });

  factory MealModel.fromMap(Map<String, dynamic> map) {
    return MealModel(
      id: map['id'] ?? '',
      profileId: map['profileId'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      mealType: map['mealType'] ?? 'lunch',
      calories: map['calories']?.toDouble(),
      protein: map['protein']?.toDouble(),
      carbs: map['carbs']?.toDouble(),
      fat: map['fat']?.toDouble(),
      notes: map['notes'],
      eatenAt: map['eatenAt'] != null
          ? (map['eatenAt'] is DateTime
              ? map['eatenAt']
              : DateTime.tryParse(map['eatenAt'].toString()) ?? DateTime.now())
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
    'name': name,
    'mealType': mealType,
    if (calories != null) 'calories': calories,
    if (protein != null) 'protein': protein,
    if (carbs != null) 'carbs': carbs,
    if (fat != null) 'fat': fat,
    if (notes != null) 'notes': notes,
    'eatenAt': eatenAt.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };
}
