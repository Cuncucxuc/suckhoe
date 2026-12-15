class HealthProfileModel {
  final String id;
  final String userId;
  final String fullName;
  final String gender;
  final DateTime dateOfBirth;
  final double height;
  final double weight;
  final String bloodType;
  final List<String> chronicDiseases;
  final List<String> allergies;
  final String? relationship;
  final String? emergencyContact;
  final String? emergencyPhone;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  HealthProfileModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.gender,
    required this.dateOfBirth,
    required this.height,
    required this.weight,
    required this.bloodType,
    this.chronicDiseases = const [],
    this.allergies = const [],
    this.relationship = 'self',
    this.emergencyContact,
    this.emergencyPhone,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month || (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  double get bmi {
    if (height <= 0) return 0;
    return weight / ((height / 100) * (height / 100));
  }

  factory HealthProfileModel.fromMap(Map<String, dynamic> map) {
    return HealthProfileModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      fullName: map['fullName'] ?? '',
      gender: map['gender'] ?? 'male',
      dateOfBirth: map['dateOfBirth'] != null
          ? (map['dateOfBirth'] is DateTime
              ? map['dateOfBirth']
              : DateTime.tryParse(map['dateOfBirth'].toString()) ?? DateTime(1990))
          : DateTime(1990),
      height: (map['height'] ?? 170.0).toDouble(),
      weight: (map['weight'] ?? 60.0).toDouble(),
      bloodType: map['bloodType'] ?? 'O+',
      chronicDiseases: List<String>.from(map['chronicDiseases'] ?? []),
      allergies: List<String>.from(map['allergies'] ?? []),
      relationship: map['relationship'] ?? 'self',
      emergencyContact: map['emergencyContact'],
      emergencyPhone: map['emergencyPhone'],
      isDefault: map['isDefault'] ?? false,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is DateTime
              ? map['createdAt']
              : DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] is DateTime
              ? map['updatedAt']
              : DateTime.tryParse(map['updatedAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'fullName': fullName,
      'gender': gender,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'height': height,
      'weight': weight,
      'bloodType': bloodType,
      'chronicDiseases': chronicDiseases,
      'allergies': allergies,
      'relationship': relationship,
      'emergencyContact': emergencyContact,
      'emergencyPhone': emergencyPhone,
      'isDefault': isDefault,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
