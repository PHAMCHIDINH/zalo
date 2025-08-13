import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Tạo cuộc trò chuyện mới hoặc lấy `chatId` nếu đã tồn tại
  Future<String> createChat(String userId1, String userId2) async {
    try {
      final chatRef = _firestore.collection('chats');

      // Tìm kiếm các cuộc trò chuyện có chứa userId1
      final snapshot =
          await chatRef.where('participants', arrayContains: userId1).get();

      print('Number of chats found for userId1: ${snapshot.docs.length}');

      // Kiểm tra từng tài liệu xem có cuộc trò chuyện nào đã tồn tại không
      for (var doc in snapshot.docs) {
        final participants = doc['participants'];
        if (participants is List && participants.contains(userId2)) {
          print('Chat already exists with ID: ${doc.id}');
          return doc.id; // Trả về chatId nếu đã tồn tại
        }
      }

      // Nếu không tồn tại, tạo cuộc trò chuyện mới
      final newChat = await chatRef.add({
        'participants': [userId1, userId2],
        'lastMessage': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
      });

      print('New chat created with ID: ${newChat.id}');
      return newChat.id;
    } on FirebaseException catch (e) {
      print('FirebaseException: ${e.message}');
      throw Exception('Failed to create chat: FirebaseException.');
    } catch (e) {
      print('Unexpected error: $e');
      throw Exception('Failed to create chat.');
    }
  }

  /// Gửi tin nhắn
  Future<void> sendMessage(
      String chatId, String senderId, String content, String type) async {
    try {
      final chatRef = _firestore.collection('chats').doc(chatId);
      final messagesRef = chatRef.collection('messages');

      // Gửi tin nhắn
      await messagesRef.add({
        'senderId': senderId,
        'content': content,
        'timestamp': FieldValue.serverTimestamp(),
        'type': type, // "text" hoặc "image"
      });

      // Cập nhật tin nhắn cuối cùng
      await chatRef.update({
        'lastMessage': type == 'text' ? content : '[${type.toUpperCase()}]',
        'lastMessageTime': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error sending message: $e');
      throw Exception('Failed to send message.');
    }
  }

  /// Lấy danh sách cuộc trò chuyện
  Stream<List<Map<String, dynamic>>> getChats(String userId) {
    try {
      return _firestore
          .collection('chats')
          .where('participants', arrayContains: userId)
          .snapshots()
          .map((snapshot) {
        // Lọc và sắp xếp các cuộc trò chuyện trong bộ nhớ
        final chats = snapshot.docs.map((doc) {
          return {
            'chatId': doc.id,
            ...doc.data(),
          };
        }).toList();

        // Sắp xếp cuộc trò chuyện theo thời gian tin nhắn cuối
        chats.sort((a, b) {
          final aTime = a['lastMessageTime']?.toDate();
          final bTime = b['lastMessageTime']?.toDate();
          if (aTime == null || bTime == null) return 0;
          return bTime.compareTo(aTime); // Sắp xếp giảm dần
        });

        return chats;
      });
    } catch (e) {
      print('Error fetching chats: $e');
      return const Stream.empty();
    }
  }

  /// Lấy danh sách tin nhắn
  Stream<List<Map<String, dynamic>>> getMessages(String chatId) {
    try {
      return _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .snapshots()
          .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
    } catch (e) {
      print('Error fetching messages: $e');
      return const Stream.empty();
    }
  }

  /// Lấy thông tin chi tiết của một cuộc trò chuyện theo ID
  Future<Map<String, dynamic>?> getChatById(String chatId) async {
    try {
      final doc = await _firestore.collection('chats').doc(chatId).get();
      return doc.data(); // Trả về dữ liệu của cuộc trò chuyện
    } catch (e) {
      print('Error fetching chat details: $e');
      return null; // Trả về null nếu có lỗi
    }
  }
}
