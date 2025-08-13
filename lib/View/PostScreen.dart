import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zalo/Model/PostModel.dart';
import 'package:zalo/UI/PostCart.dart';
import 'package:zalo/View/StartScreen.dart';
import 'package:zalo/ViewModel/AuthViewModel.dart';
import 'package:zalo/ViewModel/PostViewModel.dart';
import 'package:zalo/View/CreatePostScreen.dart';
import 'package:zalo/ViewModel/UserViewModel.dart';

class PostScreen extends StatefulWidget {
  const PostScreen({super.key});

  @override
  _PostScreenState createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  late final String userId;

  @override
  void initState() {
    super.initState();
    userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    if (userId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<UserViewModel>().loadUser(userId); // Load user details
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final postViewModel = context.read<PostViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bài viết'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthViewModel>().signOut(); // Sign out
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const StartScreen()),
                (route) => false, // Clear the navigation stack
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Status row ("Bạn đang nghĩ gì?")
          _buildStatusRow(),
          const Divider(height: 1),
          // Posts List
          Expanded(
            child: StreamBuilder<List<PostModel>>(
              stream: postViewModel.getPostsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 40),
                        const SizedBox(height: 10),
                        Text(
                          'Lỗi khi tải bài viết: ${snapshot.error}',
                          style:
                              const TextStyle(color: Colors.red, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                final posts = snapshot.data;

                if (posts == null || posts.isEmpty) {
                  return const Center(
                    child: Text(
                      'Chưa có bài viết nào.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return PostCard(post: post); // Render each post
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the status row with avatar and input prompt
  Widget _buildStatusRow() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CreatePostScreen(),
          ),
        );
      },
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Consumer<UserViewModel>(
              builder: (context, userViewModel, child) {
                final user = userViewModel.user;
                if (user != null && user.avatarUrl.isNotEmpty) {
                  return CircleAvatar(
                    backgroundImage: NetworkImage(user.avatarUrl),
                    radius: 24,
                  );
                } else {
                  return const CircleAvatar(
                    radius: 24,
                    child: Icon(Icons.person),
                  );
                }
              },
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Bạn đang nghĩ gì?',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
