import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:zalo/View/ChatScreen.dart';
import 'package:zalo/ViewModel/ChatViewModel.dart';

class ListChatScreen extends StatelessWidget {
  const ListChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatViewModel = Provider.of<ChatViewModel>(context, listen: false);
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Chats'),
        ),
        body: const Center(
          child: Text('Please log in to view chats.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: chatViewModel.getChats(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading chats.'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No conversations found.'));
          }

          final chats = snapshot.data!;
          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];
              final lastMessage = chat['lastMessage'] ?? 'No messages yet';
              final participantIds = List<String>.from(
                chat['participants'].where((id) => id != userId),
              );

              if (participantIds.isEmpty) {
                return const SizedBox
                    .shrink(); // Avoid errors for empty participants
              }

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(participantIds.first)
                    .get(),
                builder: (context, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return _buildLoadingTile();
                  }
                  if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                    return _buildErrorTile();
                  }

                  final userData =
                      userSnapshot.data!.data() as Map<String, dynamic>;
                  final userName = userData['name'] ?? 'Unknown';
                  final avatarUrl = userData['avatarUrl'] ?? '';

                  return _buildChatTile(
                    context,
                    chat,
                    userName,
                    avatarUrl,
                    lastMessage,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  /// Builds a loading tile for chats.
  Widget _buildLoadingTile() {
    return const ListTile(
      leading: CircleAvatar(child: Icon(Icons.person)),
      title: Text('Loading...'),
      subtitle: Text('Please wait'),
    );
  }

  /// Builds an error tile for chats.
  Widget _buildErrorTile() {
    return const ListTile(
      leading: CircleAvatar(child: Icon(Icons.person)),
      title: Text('User not found'),
      subtitle: Text('No user data available'),
    );
  }

  /// Builds a chat tile with user information and last message.
  Widget _buildChatTile(
    BuildContext context,
    Map<String, dynamic> chat,
    String userName,
    String avatarUrl,
    String lastMessage,
  ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
        child: avatarUrl.isEmpty ? const Icon(Icons.person) : null,
      ),
      title: Text(
        userName,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.grey),
      ),
      trailing: Text(
        _formatTimestamp(chat['lastMessageTime']),
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      onTap: () {
        final chatId = chat['chatId'];
        if (chatId != null && chatId.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(chatId: chatId),
            ),
          );
        } else {
          print('Chat ID is invalid');
        }
      },
    );
  }

  /// Formats a timestamp into a readable string.
  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';
    final date = timestamp.toDate();
    final now = DateTime.now();

    if (DateFormat.yMd().format(date) == DateFormat.yMd().format(now)) {
      return DateFormat.jm().format(date); // Time if it's today
    } else {
      return DateFormat('dd/MM/yyyy').format(date); // Date otherwise
    }
  }
}

// Widget for handling friend requests
class FriendRequestWidget extends StatelessWidget {
  final String requestId;
  final String requesterName;
  final String requesterAvatarUrl;

  const FriendRequestWidget({
    super.key,
    required this.requestId,
    required this.requesterName,
    required this.requesterAvatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: requesterAvatarUrl.isNotEmpty
            ? NetworkImage(requesterAvatarUrl)
            : null,
        child: requesterAvatarUrl.isEmpty ? const Icon(Icons.person) : null,
      ),
      title: Text(
        requesterName,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: const Text('Sent you a friend request'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.green),
            onPressed: () => _handleFriendRequest(requestId, true),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: () => _handleFriendRequest(requestId, false),
          ),
        ],
      ),
    );
  }

  void _handleFriendRequest(String requestId, bool accept) {
    final friendRequests =
        FirebaseFirestore.instance.collection('friendRequests');

    if (accept) {
      friendRequests.doc(requestId).update({'status': 'accepted'});
    } else {
      friendRequests.doc(requestId).update({'status': 'declined'});
    }
  }
}
