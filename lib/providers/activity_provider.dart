import 'dart:async';
import 'package:flutter/material.dart';
import '../models/activity_model.dart';
import '../services/activity_service.dart';
import '../services/notification_service.dart';

class ActivityProvider extends ChangeNotifier {
  final ActivityService _activityService = ActivityService();
  final NotificationService _notificationService = NotificationService();

  List<ActivityModel> _activities = [];
  int _unreadCount = 0;
  StreamSubscription<List<ActivityModel>>? _sub;
  String? _currentUid;

  List<ActivityModel> get activities => _activities;
  int get unreadCount => _unreadCount;

  void startListening(String uid) {
    if (_currentUid == uid) return;
    _currentUid = uid;
    _sub?.cancel();
    _sub = _activityService.activitiesStream(uid).listen(
      (items) {
        _activities = items;
        _unreadCount = items.where((a) => !a.isRead).length;
        notifyListeners();
      },
      onError: (e) => debugPrint('ActivityProvider stream error: $e'),
      cancelOnError: false,
    );
  }

  void stopListening() {
    _sub?.cancel();
    _sub = null;
    _currentUid = null;
    _activities = [];
    _unreadCount = 0;
  }

  Future<void> markAllRead() async {
    if (_currentUid == null) return;
    await _activityService.markAllRead(_currentUid!);
  }

  Future<void> markRead(String activityId) async {
    if (_currentUid == null) return;
    await _activityService.markRead(_currentUid!, activityId);
  }

  Future<void> deleteActivity(String activityId) async {
    if (_currentUid == null) return;
    await _activityService.deleteActivity(_currentUid!, activityId);
  }

  Future<void> clearAll() async {
    if (_currentUid == null) return;
    await _activityService.clearAll(_currentUid!);
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    await _notificationService.showLocalNotification(
        title: title, body: body);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
