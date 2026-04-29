import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadProfilePhoto(String uid, XFile file) async {
    final ref = _storage.ref().child('profile_photos/$uid.jpg');
    final bytes = await file.readAsBytes();
    final task = await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    return await task.ref.getDownloadURL();
  }

  Future<void> deleteProfilePhoto(String uid) async {
    try {
      await _storage.ref().child('profile_photos/$uid.jpg').delete();
    } catch (_) {
      // File might not exist — safe to ignore
    }
  }
}
