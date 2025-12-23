class Message {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final MessageType type;
  final bool isRead;
  final Message? replyToMessage;
  final String? reactionType;

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    required this.type,
    this.isRead = false,
    this.replyToMessage,
    this.reactionType,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      senderId: json['senderId'],
      receiverId: json['receiverId'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
      type: MessageType.values.firstWhere(
            (e) => e.name == json['type'],
        orElse: () => MessageType.text,
      ),
      isRead: json['isRead'] ?? false,
      replyToMessage: json['replyToMessage'] != null
          ? Message.fromJson(json['replyToMessage'])
          : null,
      reactionType: json['reactionType'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
      'isRead': isRead,
      'replyToMessage': replyToMessage?.toJson(),
      'reactionType': reactionType,
    };
  }

  // Helper method to check if message is a reaction
  bool get isReaction => type == MessageType.reaction;

  // Helper method to check if message is a reply
  bool get isReply => replyToMessage != null;

  // Copy with method for easy updates
  Message copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? content,
    DateTime? timestamp,
    MessageType? type,
    bool? isRead,
    Message? replyToMessage,
    String? reactionType,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      replyToMessage: replyToMessage ?? this.replyToMessage,
      reactionType: reactionType ?? this.reactionType,
    );
  }
}

enum MessageType {
  text,
  image,
  video,
  reaction,
  system,
  location,
  file,
}