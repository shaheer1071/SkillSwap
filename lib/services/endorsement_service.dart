import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/endorsement_model.dart';
import '../utils/constants.dart';

class EndorsementService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  Future<void> endorseSkill({
    required String skill,
    required String endorserUid,
    required String endorserName,
    String? endorserPhoto,
    required String endorseeUid,
    required String sessionId,
  }) async {
    final endorsement = EndorsementModel(
      endorsementId: _uuid.v4(),
      skill: skill,
      endorserUid: endorserUid,
      endorserName: endorserName,
      endorserPhoto: endorserPhoto,
      endorseeUid: endorseeUid,
      sessionId: sessionId,
      createdAt: DateTime.now(),
    );

    final batch = _db.batch();

    // Save endorsement document
    batch.set(
      _db
          .collection(AppConstants.usersCollection)
          .doc(endorseeUid)
          .collection(AppConstants.endorsementsCollection)
          .doc(endorsement.endorsementId),
      endorsement.toMap(),
    );

    // Increment endorsement count on user doc
    batch.update(
      _db.collection(AppConstants.usersCollection).doc(endorseeUid),
      {'endorsements.$skill': FieldValue.increment(1)},
    );

    await batch.commit();
  }

  Future<List<EndorsementModel>> getEndorsements(String uid) async {
    final snap = await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.endorsementsCollection)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs
        .map((d) => EndorsementModel.fromMap(d.data()))
        .toList();
  }

  Future<bool> hasEndorsed({
    required String endorserUid,
    required String sessionId,
  }) async {
    final snap = await _db
        .collection(AppConstants.usersCollection)
        .where('endorserUid', isEqualTo: endorserUid)
        .where('sessionId', isEqualTo: sessionId)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }
}
