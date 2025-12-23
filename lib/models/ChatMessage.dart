class ChatMessage {
  final int? id;
  final int senderId;
  final int receiverId;
  final String text;
  final String createdAt;
  final bool isRead;

  ChatMessage({
    this.id,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.createdAt,
    this.isRead = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      senderId: json['senderId'],
      receiverId: json['receiverId'],
      text: json['text'],
      createdAt: json['createdAt'],
      isRead: json['isRead'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'receiverId': receiverId,
      'text': text,
    };
  }
}

class Conversation {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final String? profilePicture;

  Conversation({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
    this.profilePicture,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'],
      firstName: json['firstName'] ?? "Unknown",
      lastName: json['lastName'] ?? "",
      email: json['email'] ?? "",
      lastMessage: json['lastMessage'] ?? "",
      time: json['time'] ?? "",
      unreadCount: json['unreadCount'] ?? 0,
      profilePicture: json['profilePicture'],
    );
  }
}
