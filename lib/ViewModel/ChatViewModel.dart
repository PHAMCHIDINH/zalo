import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:zalo/Service/ChatService.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  String get currentUserId => FirebaseAuth.instance.currentUser?.uid ?? '';

  /// Tạo cuộc trò chuyện
  Future<String> createChat(String userId1, String userId2) async {
    return await _chatService.createChat(userId1, userId2);
  }

  /// Gửi tin nhắn
  Future<void> sendMessage(
      String chatId, String senderId, String content, String type) async {
    await _chatService.sendMessage(chatId, senderId, content, type);
  }

  /// Lấy danh sách cuộc trò chuyện
  Stream<List<Map<String, dynamic>>> getChats(String userId) {
    return _chatService.getChats(userId);
  }

  /// Lấy danh sách tin nhắn
  Stream<List<Map<String, dynamic>>> getMessages(String chatId) {
    return _chatService.getMessages(chatId);
  }

  Future<Map<String, dynamic>?> getChatById(String chatId) async {
    final doc = await _chatService.getChatById(chatId);
    return doc;
  }
}
