class SessionRating {
  final String raterId;
  final double stars;
  final String comment;

  const SessionRating({required this.raterId, required this.stars, required this.comment});

  Map<String, dynamic> toMap() => {'raterId': raterId, 'stars': stars, 'comment': comment};

  factory SessionRating.fromMap(Map<dynamic, dynamic> m) => SessionRating(
        raterId: m['raterId'] ?? '',
        stars: (m['stars'] ?? 0).toDouble(),
        comment: m['comment'] ?? '',
      );
}

class SessionModel {
  final String sessionId;
  final List<String> participants;
  final String skill;
  final DateTime scheduledAt;
  final String status; // upcoming / completed / cancelled
  final List<SessionRating> ratings;
  final String chatId;

  const SessionModel({
    required this.sessionId,
    required this.participants,
    required this.skill,
    required this.scheduledAt,
    required this.status,
    required this.ratings,
    required this.chatId,
  });

  Map<String, dynamic> toMap() => {
        'sessionId': sessionId,
        'participants': participants,
        'skill': skill,
        'scheduledAt': scheduledAt.toIso8601String(),
        'status': status,
        'ratings': ratings.map((r) => r.toMap()).toList(),
        'chatId': chatId,
      };

  factory SessionModel.fromMap(Map<String, dynamic> m) => SessionModel(
        sessionId: m['sessionId'] ?? '',
        participants: List<String>.from(m['participants'] ?? []),
        skill: m['skill'] ?? '',
        scheduledAt: DateTime.parse(m['scheduledAt']),
        status: m['status'] ?? 'upcoming',
        ratings: (m['ratings'] as List<dynamic>? ?? [])
            .map((r) => SessionRating.fromMap(r as Map))
            .toList(),
        chatId: m['chatId'] ?? '',
      );
}
