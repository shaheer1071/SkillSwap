import 'package:flutter/material.dart';
import '../models/session_model.dart';
import '../services/session_service.dart';
import '../services/firestore_service.dart';

class SessionProvider extends ChangeNotifier {
  final SessionService _sessionService = SessionService();
  final FirestoreService _firestoreService = FirestoreService();

  List<SessionModel> _sessions = [];
  bool _isLoading = false;
  String? _error;

  List<SessionModel> get sessions => _sessions;
  List<SessionModel> get upcoming =>
      _sessions.where((s) => s.status == 'upcoming').toList();
  List<SessionModel> get completed =>
      _sessions.where((s) => s.status == 'completed').toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSessions(String uid) async {
    _isLoading = true;
    notifyListeners();
    try {
      _sessions = await _sessionService.getUserSessions(uid);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> scheduleSession({
    required String myUid,
    required String partnerUid,
    required String skill,
    required DateTime scheduledAt,
    required String chatId,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final session = await _sessionService.scheduleSession(
        myUid: myUid,
        partnerUid: partnerUid,
        skill: skill,
        scheduledAt: scheduledAt,
        chatId: chatId,
      );
      _sessions.insert(0, session);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelSession(String sessionId) async {
    try {
      await _firestoreService.deleteSession(sessionId);
      _sessions.removeWhere((s) => s.sessionId == sessionId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> submitRating({
    required String sessionId,
    required String raterId,
    required String rateeUid,
    required double stars,
    required String comment,
  }) async {
    try {
      await _sessionService.submitRating(
        sessionId: sessionId,
        raterId: raterId,
        rateeUid: rateeUid,
        stars: stars,
        comment: comment,
      );
      await loadSessions(raterId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}
