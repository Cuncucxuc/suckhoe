class HealthRecordModel {
  final String id;
  final String profileId;
  final String userId;
  final double? weight;
  final double? height;
  final int? systolicBP;
  final int? diastolicBP;
  final int? heartRate;
  final double? bloodSugar;
  final double? temperature;
  final double? oxygenSaturation;
  final String? notes;
  final DateTime recordedAt;
  final DateTime createdAt;

  HealthRecordModel({
    required this.id,
    required this.profileId,
    required this.userId,
    this.weight,
    this.height,
    this.systolicBP,
    this.diastolicBP,
    this.heartRate,
    this.bloodSugar,
    this.temperature,
    this.oxygenSaturation,
    this.notes,
    required this.recordedAt,
    required this.createdAt,
  });

  factory HealthRecordModel.fromMap(Map<String, dynamic> map) {
    return HealthRecordModel(
      id: map['id'] ?? '',
      profileId: map['profileId'] ?? '',
      userId: map['userId'] ?? '',
      weight: map['weight']?.toDouble(),
      height: map['height']?.toDouble(),
      systolicBP: map['systolicBP']?.toInt(),
      diastolicBP: map['diastolicBP']?.toInt(),
      heartRate: map['heartRate']?.toInt(),
      bloodSugar: map['bloodSugar']?.toDouble(),
      temperature: map['temperature']?.toDouble(),
      oxygenSaturation: map['oxygenSaturation']?.toDouble(),
      notes: map['notes'],
      recordedAt: map['recordedAt'] != null
          ? (map['recordedAt'] is DateTime
              ? map['recordedAt']
              : DateTime.tryParse(map['recordedAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is DateTime
              ? map['createdAt']
              : DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'profileId': profileId,
      'userId': userId,
      if (weight != null) 'weight': weight,
      if (height != null) 'height': height,
      if (systolicBP != null) 'systolicBP': systolicBP,
      if (diastolicBP != null) 'diastolicBP': diastolicBP,
      if (heartRate != null) 'heartRate': heartRate,
      if (bloodSugar != null) 'bloodSugar': bloodSugar,
      if (temperature != null) 'temperature': temperature,
      if (oxygenSaturation != null) 'oxygenSaturation': oxygenSaturation,
      if (notes != null) 'notes': notes,
      'recordedAt': recordedAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
