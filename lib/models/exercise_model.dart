class ExerciseModel {
  final String id;
  final String profileId;
  final String userId;
  final String name;
  final String category;
  final int durationMinutes;
  final int? caloriesBurned;
  final int? steps;
  final double? distanceKm;
  final String intensity;
  final String? notes;
  final DateTime exercisedAt;
  final DateTime createdAt;

  ExerciseModel({
    required this.id,
    required this.profileId,
    required this.userId,
    required this.name,
    required this.category,
    required this.durationMinutes,
    this.caloriesBurned,
    this.steps,
    this.distanceKm,
    this.intensity = 'medium',
    this.notes,
    required this.exercisedAt,
    required this.createdAt,
  });

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      id: map['id'] ?? '',
      profileId: map['profileId'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? 'other',
      durationMinutes: map['durationMinutes']?.toInt() ?? 0,
      caloriesBurned: map['caloriesBurned']?.toInt(),
      steps: map['steps']?.toInt(),
      distanceKm: map['distanceKm']?.toDouble(),
      intensity: map['intensity'] ?? 'medium',
      notes: map['notes'],
      exercisedAt: map['exercisedAt'] != null
          ? (map['exercisedAt'] is DateTime
              ? map['exercisedAt']
              : DateTime.tryParse(map['exercisedAt'].toString()) ?? DateTime.now())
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
    'category': category,
    'durationMinutes': durationMinutes,
    if (caloriesBurned != null) 'caloriesBurned': caloriesBurned,
    if (steps != null) 'steps': steps,
    if (distanceKm != null) 'distanceKm': distanceKm,
    'intensity': intensity,
    if (notes != null) 'notes': notes,
    'exercisedAt': exercisedAt.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };
}
