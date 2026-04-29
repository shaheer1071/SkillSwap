import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../services/matching_service.dart';
import '../models/match_model.dart';

class UserProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();
  final MatchingService _matchingService = MatchingService();

  UserModel? _user;
  List<MatchModel> _matches = [];
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  List<MatchModel> get matches => _matches;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasProfile => _user != null && _user!.name.isNotEmpty;

  Future<void> loadUser(String uid) async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await _firestoreService.getUser(uid);
      if (_user != null) await _loadMatches(uid);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadMatches(String uid) async {
    final raw = await _firestoreService.getMatches(uid);
    _matches = await _matchingService.resolveMatchUsers(raw);
  }

  Future<bool> saveProfile(UserModel user, {XFile? photoFile}) async {
    _isLoading = true;
    notifyListeners();
    try {
      String? photoUrl = user.photoUrl;
      if (photoFile != null) {
        photoUrl = await _storageService.uploadProfilePhoto(user.uid, photoFile);
      }
      final updated = user.copyWith(photoUrl: photoUrl);
      await _firestoreService.updateUser(updated);

      // Re-run matching whenever the profile is saved
      await _matchingService.computeAndSaveMatches(updated);
      _user = updated;
      await _loadMatches(updated.uid);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createProfile(UserModel user, {XFile? photoFile}) async {
    _isLoading = true;
    notifyListeners();
    try {
      String? photoUrl = user.photoUrl;
      if (photoFile != null) {
        photoUrl = await _storageService.uploadProfilePhoto(user.uid, photoFile);
      }
      final updated = user.copyWith(photoUrl: photoUrl);
      await _firestoreService.createUser(updated);
      await _matchingService.computeAndSaveMatches(updated);
      _user = updated;
      await _loadMatches(updated.uid);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> removeMatch(String matchedUid) async {
    if (_user == null) return false;
    try {
      await _firestoreService.deleteMatch(_user!.uid, matchedUid);
      _matches.removeWhere((m) => m.matchedUid == matchedUid);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  void clear() {
    _user = null;
    _matches = [];
    _error = null;
    notifyListeners();
  }
}
