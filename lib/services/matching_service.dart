import '../models/user_model.dart';
import '../models/match_model.dart';
import 'firestore_service.dart';
import 'activity_service.dart';

/// SkillSwap Matching Algorithm
///
/// A valid match requires BIDIRECTIONAL skill overlap:
///   - Candidate can teach at least one skill the current user wants to learn, AND
///   - Candidate wants to learn at least one skill the current user can teach.
///
/// Match score = (skills I can offer them) + (skills they can offer me).
/// Higher score = better match. Only the top 20 matches are stored.
class MatchingService {
  final FirestoreService _firestoreService = FirestoreService();
  final ActivityService _activityService = ActivityService();

  Future<List<MatchModel>> computeAndSaveMatches(UserModel currentUser) async {
    // Step 1: Fetch all users except the current user
    final allUsers = await _firestoreService.getAllUsers(excludeUid: currentUser.uid);

    final myTeachSkills = currentUser.teachableSkillNames.map((s) => s.toLowerCase()).toSet();
    final myLearnSkills = currentUser.wantToLearn.map((s) => s.toLowerCase()).toSet();

    // Step 2: Score each candidate
    final scored = <MatchModel>[];

    for (final candidate in allUsers) {
      final theirTeachSkills =
          candidate.teachableSkillNames.map((s) => s.toLowerCase()).toSet();
      final theirLearnSkills =
          candidate.wantToLearn.map((s) => s.toLowerCase()).toSet();

      // Skills this candidate can teach me (they teach ∩ I want)
      final theyCanTeachMe = theirTeachSkills.intersection(myLearnSkills);

      // Skills I can teach this candidate (I teach ∩ they want)
      final iCanTeachThem = myTeachSkills.intersection(theirLearnSkills);

      // Bidirectional requirement: both directions must have at least one overlap
      if (theyCanTeachMe.isEmpty || iCanTeachThem.isEmpty) continue;

      // Score rewards both directions equally
      final score = theyCanTeachMe.length + iCanTeachThem.length;

      scored.add(MatchModel(
        matchedUid: candidate.uid,
        score: score,
        matchedAt: DateTime.now(),
        status: 'pending',
      ));
    }

    // Step 3: Sort by score descending, take top 20
    scored.sort((a, b) => b.score.compareTo(a.score));
    final topMatches = scored.take(20).toList();

    // Step 4: Persist matches and write activity for each new match
    for (final match in topMatches) {
      await _firestoreService.saveMatch(currentUser.uid, match);

      // Notify the matched user about the new match
      await _activityService.writeActivity(
        targetUid: match.matchedUid,
        type: 'new_match',
        title: 'New skill match found!',
        body:
            '${currentUser.name} can swap skills with you. Say hello!',
        actorUid: currentUser.uid,
        actorName: currentUser.name,
        actorPhoto: currentUser.photoUrl,
      );
    }

    // Also notify the current user if new matches were found
    if (topMatches.isNotEmpty) {
      await _activityService.writeActivity(
        targetUid: currentUser.uid,
        type: 'new_match',
        title: '${topMatches.length} new match${topMatches.length > 1 ? 'es' : ''} found!',
        body: 'Check your Discover tab to connect with skill partners.',
      );
    }

    return topMatches;
  }

  /// Resolve full UserModel details for a list of MatchModel records.
  Future<List<MatchModel>> resolveMatchUsers(List<MatchModel> matches) async {
    final resolved = <MatchModel>[];
    for (final match in matches) {
      final user = await _firestoreService.getUser(match.matchedUid);
      if (user != null) resolved.add(match.withUser(user));
    }
    return resolved;
  }
}
