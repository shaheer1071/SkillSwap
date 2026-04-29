import 'package:firebase_database/firebase_database.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  String _chatId(String uid1, String uid2) {
    final sorted = [uid1, uid2]..sort();
    return '${sorted[0]}_${sorted[1]}';
  }

  /// Creates or retrieves a chat between two users.
  Future<String> getOrCreateChat(String myUid, String otherUid) async {
    final chatId = _chatId(myUid, otherUid);
    final ref = _db.ref('chats/$chatId');
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'participants': [myUid, otherUid],
        'lastMessage': '',
        'lastMessageTime': ServerValue.timestamp,
      });
    }
    return chatId;
  }

  Stream<List<MessageModel>> messagesStream(String chatId) {
    return _db
        .ref('messages/$chatId')
        .orderByChild('timestamp')
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return [];
      final data = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
      return data.entries
          .map((e) => MessageModel.fromMap(e.key as String, Map<dynamic, dynamic>.from(e.value as Map)))
          .toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    });
  }

  Future<void> sendMessage(String chatId, MessageModel message) async {
    final msgRef = _db.ref('messages/$chatId').push();
    await msgRef.set(message.toMap());

    // Update chat metadata
    await _db.ref('chats/$chatId').update({
      'lastMessage': message.type == 'session_request' ? '📅 Session Request' : message.text,
      'lastMessageTime': ServerValue.timestamp,
    });
  }

  Stream<List<ChatModel>> userChatsStream(String uid) {
    return _db
        .ref('chats')
        .orderByChild('lastMessageTime')
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return [];
      final data = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
      return data.entries
          .where((e) {
            final participants = List<dynamic>.from(
              (e.value as Map)['participants'] ?? [],
            );
            return participants.contains(uid);
          })
          .map((e) => ChatModel.fromMap(e.key as String, Map<dynamic, dynamic>.from(e.value as Map)))
          .toList()
        ..sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
    });
  }
}
