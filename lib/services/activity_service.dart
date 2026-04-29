import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/activity_model.dart';
import '../utils/constants.dart';

class ActivityService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  Stream<List<ActivityModel>> activitiesStream(String uid) {
    return _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.activitiesCollection)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ActivityModel.fromMap(d.data())).toList());
  }

  Future<int> unreadCount(String uid) async {
    final snap = await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.activitiesCollection)
        .where('isRead', isEqualTo: false)
        .count()
        .get();
    return snap.count ?? 0;
  }

  Future<void> writeActivity({
    required String targetUid,
    required String type,
    required String title,
    required String body,
    String? actorUid,
    String? actorName,
    String? actorPhoto,
    Map<String, dynamic>? metadata,
  }) async {
    final activity = ActivityModel(
      activityId: _uuid.v4(),
      type: type,
      title: title,
      body: body,
      targetUid: targetUid,
      actorUid: actorUid,
      actorName: actorName,
      actorPhoto: actorPhoto,
      metadata: metadata,
      isRead: false,
      createdAt: DateTime.now(),
    );

    await _db
        .collection(AppConstants.usersCollection)
        .doc(targetUid)
        .collection(AppConstants.activitiesCollection)
        .doc(activity.activityId)
        .set(activity.toMap());
  }

  Future<void> markAllRead(String uid) async {
    final snap = await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.activitiesCollection)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> markRead(String uid, String activityId) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.activitiesCollection)
        .doc(activityId)
        .update({'isRead': true});
  }

  Future<void> deleteActivity(String uid, String activityId) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.activitiesCollection)
        .doc(activityId)
        .delete();
  }

  Future<void> clearAll(String uid) async {
    final snap = await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.activitiesCollection)
        .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
