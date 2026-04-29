class ChatModel {
  final String chatId;
  final List<String> participants;
  final String lastMessage;
  final DateTime lastMessageTime;
  final String? otherUserName;
  final String? otherUserPhoto;
  final int unreadCount;

  const ChatModel({
    required this.chatId,
    required this.participants,
    required this.lastMessage,
    required this.lastMessageTime,
    this.otherUserName,
    this.otherUserPhoto,
    this.unreadCount = 0,
  });

  factory ChatModel.fromMap(String id, Map<dynamic, dynamic> m) => ChatModel(
        chatId: id,
        participants: List<String>.from(m['participants'] ?? []),
        lastMessage: m['lastMessage'] ?? '',
        lastMessageTime: m['lastMessageTime'] != null
            ? DateTime.fromMillisecondsSinceEpoch(m['lastMessageTime'] as int)
            : DateTime.now(),
        unreadCount: m['unreadCount'] ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'participants': participants,
        'lastMessage': lastMessage,
        'lastMessageTime': lastMessageTime.millisecondsSinceEpoch,
        'unreadCount': unreadCount,
      };
}
