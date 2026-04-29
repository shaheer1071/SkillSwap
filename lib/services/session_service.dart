import 'package:uuid/uuid.dart';
import '../models/session_model.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';
import 'firestore_service.dart';
import 'chat_service.dart';
import 'activity_service.dart';

class SessionService {
  final FirestoreService _firestoreService = FirestoreService();
  final ChatService _chatService = ChatService();
  final ActivityService _activityService = ActivityService();
  final _uuid = const Uuid();

  Future<SessionModel> scheduleSession({
    required String myUid,
    required String partnerUid,
    required String skill,
    required DateTime scheduledAt,
    required String chatId,
  }) async {
    final session = SessionModel(
      sessionId: _uuid.v4(),
      participants: [myUid, partnerUid],
      skill: skill,
      scheduledAt: scheduledAt,
      status: 'upcoming',
      ratings: [],
      chatId: chatId,
    );

    await _firestoreService.saveSession(session);

    // Notify both participants
    final scheduler = await _firestoreService.getUser(myUid);
    final dateStr =
        '${scheduledAt.day}/${scheduledAt.month}/${scheduledAt.year}';
    await _activityService.writeActivity(
      targetUid: partnerUid,
      type: 'session_scheduled',
      title: 'New session scheduled!',
      body:
          '${scheduler?.name ?? 'Someone'} scheduled a $skill session on $dateStr.',
      actorUid: myUid,
      actorName: scheduler?.name,
      actorPhoto: scheduler?.photoUrl,
      metadata: {'sessionId': session.sessionId, 'skill': skill},
    );

    // Send a session request card into the chat
    final message = MessageModel(
      messageId: _uuid.v4(),
      senderId: myUid,
      text: 'Session request for "$skill"',
      timestamp: DateTime.now(),
      type: 'session_request',
      sessionDate: scheduledAt,
      sessionSkill: skill,
    );
    await _chatService.sendMessage(chatId, message);

    return session;
  }

  Future<void> submitRating({
    required String sessionId,
    required String raterId,
    required String rateeUid,
    required double stars,
    required String comment,
  }) async {
    final rating = SessionRating(raterId: raterId, stars: stars, comment: comment);
    await _firestoreService.addRating(sessionId, rating);

    // Recalculate ratee's average rating from all their sessions
    final sessions = await _firestoreService.getUserSessions(rateeUid);
    final allRatings = sessions
        .expand((s) => s.ratings)
        .where((r) => r.raterId != rateeUid)
        .toList();

    if (allRatings.isNotEmpty) {
      final avg = allRatings.map((r) => r.stars).reduce((a, b) => a + b) / allRatings.length;
      final completedSessions =
          sessions.where((s) => s.status == 'completed').length;
      await _firestoreService.updateUserRating(rateeUid, avg, completedSessions);
    }
  }

  Future<List<SessionModel>> getUserSessions(String uid) =>
      _firestoreService.getUserSessions(uid);

  Future<void> getUserProfile(UserModel user) async {}
}
