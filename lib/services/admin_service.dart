import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/skill_model.dart';
import '../models/report_model.dart';
import '../models/session_model.dart';
import '../utils/constants.dart';

class AdminService {
  final _db = FirebaseFirestore.instance;

  // ── Dashboard ─────────────────────────────────────────────────────────────

  Future<Map<String, int>> getDashboardStats() async {
    final results = await Future.wait([
      _db.collection(AppConstants.usersCollection).get(),
      _db
          .collection(AppConstants.skillsCollection)
          .where('status', isEqualTo: 'pending')
          .get(),
      _db
          .collection(AppConstants.reportsCollection)
          .where('status', isEqualTo: 'pending')
          .get(),
      _db
          .collection(AppConstants.sessionsCollection)
          .where('status', isEqualTo: 'completed')
          .get(),
    ]);
    return {
      'totalUsers': results[0].docs
          .where((d) =>
              d.data()['role'] != 'admin' && d.data()['isAdmin'] != true)
          .length,
      'pendingSkills': results[1].docs.length,
      'pendingReports': results[2].docs.length,
      'completedSessions': results[3].docs.length,
    };
  }

  // ── Users ─────────────────────────────────────────────────────────────────

  Stream<List<UserModel>> usersStream() => _db
      .collection(AppConstants.usersCollection)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => UserModel.fromMap(d.data()))
          .where((u) => u.role != 'admin') // role is resolved from both isAdmin & role fields
          .toList());

  Future<void> blockUser(String uid) => _db
      .collection(AppConstants.usersCollection)
      .doc(uid)
      .update({'isBlocked': true});

  Future<void> unblockUser(String uid) => _db
      .collection(AppConstants.usersCollection)
      .doc(uid)
      .update({'isBlocked': false});

  Future<void> deleteUser(String uid) =>
      _db.collection(AppConstants.usersCollection).doc(uid).delete();

  // ── Skills ────────────────────────────────────────────────────────────────

  Stream<List<SkillModel>> skillsStream({String? status}) {
    // Filter client-side to avoid composite index requirement
    Query<Map<String, dynamic>> q =
        _db.collection(AppConstants.skillsCollection);
    if (status != null) q = q.where('status', isEqualTo: status);
    return q.snapshots().map((snap) {
      final list =
          snap.docs.map((d) => SkillModel.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> approveSkill(String id) => _db
      .collection(AppConstants.skillsCollection)
      .doc(id)
      .update({'status': 'approved'});

  Future<void> rejectSkill(String id) => _db
      .collection(AppConstants.skillsCollection)
      .doc(id)
      .update({'status': 'rejected'});

  Future<void> deleteSkill(String id) =>
      _db.collection(AppConstants.skillsCollection).doc(id).delete();

  // ── Reports ───────────────────────────────────────────────────────────────

  Stream<List<ReportModel>> reportsStream({String? status}) {
    // Filter client-side to avoid composite index requirement
    Query<Map<String, dynamic>> q =
        _db.collection(AppConstants.reportsCollection);
    if (status != null) q = q.where('status', isEqualTo: status);
    return q.snapshots().map((snap) {
      final list =
          snap.docs.map((d) => ReportModel.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> resolveReport(String id) => _db
      .collection(AppConstants.reportsCollection)
      .doc(id)
      .update({'status': 'resolved'});

  Future<void> dismissReport(String id) => _db
      .collection(AppConstants.reportsCollection)
      .doc(id)
      .update({'status': 'dismissed'});

  Future<void> deleteReport(String id) =>
      _db.collection(AppConstants.reportsCollection).doc(id).delete();

  // ── Sessions ──────────────────────────────────────────────────────────────

  Stream<List<SessionModel>> sessionsStream({String? status}) {
    // Filter client-side to avoid composite index requirement
    Query<Map<String, dynamic>> q =
        _db.collection(AppConstants.sessionsCollection);
    if (status != null) q = q.where('status', isEqualTo: status);
    return q.snapshots().map((snap) {
      final list =
          snap.docs.map((d) => SessionModel.fromMap(d.data())).toList();
      list.sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
      return list;
    });
  }

  Future<void> cancelSession(String id) => _db
      .collection(AppConstants.sessionsCollection)
      .doc(id)
      .update({'status': 'cancelled'});

  Future<void> deleteSession(String id) =>
      _db.collection(AppConstants.sessionsCollection).doc(id).delete();

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<Map<String, String>> resolveUserNames(List<String> uids) async {
    final map = <String, String>{};
    await Future.wait(uids.toSet().map((uid) async {
      final doc = await _db
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();
      map[uid] = doc.data()?['name'] ?? uid.substring(0, 6);
    }));
    return map;
  }
}
