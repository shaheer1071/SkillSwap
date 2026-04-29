import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/match_model.dart';
import '../models/session_model.dart';
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Users ──────────────────────────────────────────────
  Future<bool> userExists(String uid) async {
    final doc = await _db.collection(AppConstants.usersCollection).doc(uid).get();
    return doc.exists;
  }

  Future<void> createUser(UserModel user) async {
    await _db.collection(AppConstants.usersCollection).doc(user.uid).set(user.toMap());
  }

  Future<void> updateUser(UserModel user) async {
    await _db.collection(AppConstants.usersCollection).doc(user.uid).update(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection(AppConstants.usersCollection).doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!);
  }

  Stream<UserModel?> userStream(String uid) {
    return _db.collection(AppConstants.usersCollection).doc(uid).snapshots().map(
          (snap) => snap.exists ? UserModel.fromMap(snap.data()!) : null,
        );
  }

  Future<List<UserModel>> getAllUsers({String? excludeUid}) async {
    final query = await _db.collection(AppConstants.usersCollection).get();
    return query.docs
        .where((d) => d.id != excludeUid)
        .map((d) => UserModel.fromMap(d.data()))
        .toList();
  }

  // ── Matches ────────────────────────────────────────────
  Future<void> saveMatch(String uid, MatchModel match) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.matchesCollection)
        .doc(match.matchedUid)
        .set(match.toMap());
  }

  Future<List<MatchModel>> getMatches(String uid) async {
    final snap = await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.matchesCollection)
        .orderBy('score', descending: true)
        .get();
    return snap.docs.map((d) => MatchModel.fromMap(d.data())).toList();
  }

  Future<void> updateMatchStatus(String uid, String matchedUid, String status) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.matchesCollection)
        .doc(matchedUid)
        .update({'status': status});
  }

  // ── Sessions ───────────────────────────────────────────
  Future<void> saveSession(SessionModel session) async {
    await _db
        .collection(AppConstants.sessionsCollection)
        .doc(session.sessionId)
        .set(session.toMap());
  }

  Future<List<SessionModel>> getUserSessions(String uid) async {
    final snap = await _db
        .collection(AppConstants.sessionsCollection)
        .where('participants', arrayContains: uid)
        .orderBy('scheduledAt', descending: true)
        .get();
    return snap.docs.map((d) => SessionModel.fromMap(d.data())).toList();
  }

  Future<void> addRating(String sessionId, SessionRating rating) async {
    await _db.collection(AppConstants.sessionsCollection).doc(sessionId).update({
      'ratings': FieldValue.arrayUnion([rating.toMap()]),
      'status': 'completed',
    });
  }

  Future<void> updateUserRating(String uid, double newRating, int sessionCount) async {
    await _db.collection(AppConstants.usersCollection).doc(uid).update({
      'rating': newRating,
      'sessionsCount': sessionCount,
    });
  }

  Future<void> incrementUserHours(String uid) async {
    await _db.collection(AppConstants.usersCollection).doc(uid).update({
      'totalHours': FieldValue.increment(1),
    });
  }

  // ── Delete ─────────────────────────────────────────────
  Future<void> deleteSession(String sessionId) async {
    await _db.collection(AppConstants.sessionsCollection).doc(sessionId).delete();
  }

  Future<void> deleteMatch(String uid, String matchedUid) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.matchesCollection)
        .doc(matchedUid)
        .delete();
  }

  Future<void> deleteUser(String uid) async {
    await _db.collection(AppConstants.usersCollection).doc(uid).delete();
  }

  // ── FCM Token ──────────────────────────────────────────
  Future<void> saveFcmToken(String uid, String token) async {
    await _db.collection(AppConstants.usersCollection).doc(uid).update({
      'fcmToken': token,
    });
  }

  Future<String?> getFcmToken(String uid) async {
    final doc =
        await _db.collection(AppConstants.usersCollection).doc(uid).get();
    return doc.data()?['fcmToken'] as String?;
  }
}
