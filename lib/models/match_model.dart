import 'user_model.dart';

class MatchModel {
  final String matchedUid;
  final int score; // number of overlapping skills (higher = better match)
  final DateTime matchedAt;
  final String status; // pending / connected / declined
  final UserModel? userDetails; // populated when displaying

  const MatchModel({
    required this.matchedUid,
    required this.score,
    required this.matchedAt,
    required this.status,
    this.userDetails,
  });

  Map<String, dynamic> toMap() => {
        'matchedUid': matchedUid,
        'score': score,
        'matchedAt': matchedAt.toIso8601String(),
        'status': status,
      };

  factory MatchModel.fromMap(Map<String, dynamic> m) => MatchModel(
        matchedUid: m['matchedUid'] ?? '',
        score: m['score'] ?? 0,
        matchedAt: m['matchedAt'] != null
            ? DateTime.parse(m['matchedAt'])
            : DateTime.now(),
        status: m['status'] ?? 'pending',
      );

  MatchModel withUser(UserModel user) => MatchModel(
        matchedUid: matchedUid,
        score: score,
        matchedAt: matchedAt,
        status: status,
        userDetails: user,
      );
}
