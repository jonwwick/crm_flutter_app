class ChatMessage {
  final int id;
  final String content;
  final int userId;
  final String senderName;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.content,
    required this.userId,
    required this.senderName,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? 0,
      content: json['content'] ?? '',
      userId: json['userId'] ?? 0,
      senderName: json['sender']?['name'] ?? 'Người dùng',
      createdAt:
          json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : DateTime.now(),
    );
  }
}
