class ReminderModel {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final String type;
  final String time;
  final List<int> repeatDays;
  final bool isEnabled;
  final DateTime createdAt;

  ReminderModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.type,
    required this.time,
    this.repeatDays = const [],
    this.isEnabled = true,
    required this.createdAt,
  });

  factory ReminderModel.fromMap(Map<String, dynamic> map) {
    return ReminderModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'],
      type: map['type'] ?? 'custom',
      time: map['time'] ?? '08:00',
      repeatDays: List<int>.from(map['repeatDays'] ?? []),
      isEnabled: map['isEnabled'] ?? true,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is DateTime
              ? map['createdAt']
              : DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'title': title,
    if (description != null) 'description': description,
    'type': type,
    'time': time,
    'repeatDays': repeatDays,
    'isEnabled': isEnabled,
    'createdAt': createdAt.toIso8601String(),
  };
}
