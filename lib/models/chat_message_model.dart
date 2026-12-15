class ChatMessageModel {
  final String id;
  final String userId;
  final String content;
  final bool isUser;
  final DateTime createdAt;
  final bool isLoading;

  ChatMessageModel({
    required this.id,
    required this.userId,
    required this.content,
    required this.isUser,
    required this.createdAt,
    this.isLoading = false,
  });

  factory ChatMessageModel.fromMap(Map<String, dynamic> map) {
    return ChatMessageModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      content: map['content'] ?? '',
      isUser: map['isUser'] ?? true,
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
    'content': content,
    'isUser': isUser,
    'createdAt': createdAt.toIso8601String(),
  };

  ChatMessageModel copyWith({bool? isLoading, String? content}) {
    return ChatMessageModel(
      id: id,
      userId: userId,
      content: content ?? this.content,
      isUser: isUser,
      createdAt: createdAt,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
