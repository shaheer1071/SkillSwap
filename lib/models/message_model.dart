class MessageModel {
  final String messageId;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final String type; // text / session_request

  // Only present when type == 'session_request'
  final DateTime? sessionDate;
  final String? sessionSkill;

  const MessageModel({
    required this.messageId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.type,
    this.sessionDate,
    this.sessionSkill,
  });

  factory MessageModel.fromMap(String id, Map<dynamic, dynamic> m) => MessageModel(
        messageId: id,
        senderId: m['senderId'] ?? '',
        text: m['text'] ?? '',
        timestamp: DateTime.fromMillisecondsSinceEpoch(m['timestamp'] as int? ?? 0),
        type: m['type'] ?? 'text',
        sessionDate: m['sessionDate'] != null
            ? DateTime.fromMillisecondsSinceEpoch(m['sessionDate'] as int)
            : null,
        sessionSkill: m['sessionSkill'],
      );

  Map<String, dynamic> toMap() => {
        'senderId': senderId,
        'text': text,
        'timestamp': timestamp.millisecondsSinceEpoch,
        'type': type,
        if (sessionDate != null) 'sessionDate': sessionDate!.millisecondsSinceEpoch,
        if (sessionSkill != null) 'sessionSkill': sessionSkill,
      };
}
