import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../services/chat_service.dart';
import '../services/firestore_service.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();
  final FirestoreService _firestoreService = FirestoreService();

  final List<ChatModel> _chats = [];
  final bool _isLoading = false;

  List<ChatModel> get chats => _chats;
  bool get isLoading => _isLoading;

  Stream<List<ChatModel>> chatsStream(String uid) {
    return _chatService.userChatsStream(uid).asyncMap((chats) async {
      final enriched = <ChatModel>[];
      for (final chat in chats) {
        final otherId =
            chat.participants.firstWhere((p) => p != uid, orElse: () => '');
        if (otherId.isEmpty) continue;
        final other = await _firestoreService.getUser(otherId);
        enriched.add(ChatModel(
          chatId: chat.chatId,
          participants: chat.participants,
          lastMessage: chat.lastMessage,
          lastMessageTime: chat.lastMessageTime,
          otherUserName: other?.name,
          otherUserPhoto: other?.photoUrl,
        ));
      }
      return enriched;
    });
  }

  Stream<List<MessageModel>> messagesStream(String chatId) =>
      _chatService.messagesStream(chatId);

  Future<String> getOrCreateChat(String myUid, String otherUid) =>
      _chatService.getOrCreateChat(myUid, otherUid);

  Future<void> sendMessage(String chatId, MessageModel message) =>
      _chatService.sendMessage(chatId, message);
}
