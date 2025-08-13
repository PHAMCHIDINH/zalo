import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:zalo/Model/PostModel.dart';

import 'package:zalo/Model/UserModel.dart';
import 'package:zalo/Service/CloudinaryService.dart';
import 'package:zalo/UI/EditProfileDialog.dart';
import 'package:zalo/UI/PostCart.dart';
import 'package:zalo/ViewModel/UserViewModel.dart';
import 'package:zalo/ViewModel/PostViewModel.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;

  const UserProfileScreen({super.key, required this.userId});

  @override
  _UserProfileScreenState createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final CloudinaryService _cloudinaryService = CloudinaryService();
  late final String userId;

  @override
  void initState() {
    super.initState();
    userId = widget.userId; // Gán giá trị từ widget.userId
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserViewModel>().loadUser(userId);
      context.read<PostViewModel>().loadPostsByUserId(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final userViewModel = context.watch<UserViewModel>();
    final postViewModel = context.watch<PostViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Thông tin cá nhân"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: userViewModel.user != null
                ? () => _openEditDialog(context, userViewModel.user!)
                : null,
          ),
        ],
      ),
      body: _buildBody(userViewModel, postViewModel),
    );
  }

  Widget _buildBody(UserViewModel userViewModel, PostViewModel postViewModel) {
    if (userViewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (userViewModel.errorMessage != null) {
      return _buildErrorState(userViewModel.errorMessage!);
    }

    final user = userViewModel.user;
    if (user == null) {
      return _buildEmptyState('Không tìm thấy thông tin người dùng.');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAvatar(user),
          const SizedBox(height: 20),
          _buildUserInfo(user),
          const SizedBox(height: 20),
          _buildUserPosts(postViewModel),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, color: Colors.red, size: 40),
          const SizedBox(height: 10),
          Text(
            message,
            style: const TextStyle(color: Colors.red, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Text(
        message,
        style: const TextStyle(color: Colors.grey, fontSize: 16),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildAvatar(UserModel user) {
    return Center(
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(60)),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            radius: 50,
            backgroundImage: user.avatarUrl.isNotEmpty
                ? NetworkImage(user.avatarUrl)
                : const AssetImage('assets/images/user.png') as ImageProvider,
            backgroundColor: Colors.grey.shade200,
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfo(UserModel user) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Tên người dùng', user.name),
            const SizedBox(height: 10),
            _buildInfoRow('Số điện thoại', user.phone),
            const SizedBox(height: 10),
            _buildInfoRow(
                'Tiểu sử', user.bio.isEmpty ? "Chưa cập nhật" : user.bio),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$label: ",
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: Colors.black, fontSize: 16),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.normal, fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildUserPosts(PostViewModel postViewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bài viết của bạn',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (postViewModel.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (postViewModel.errorMessage != null)
          _buildErrorState(postViewModel.errorMessage!)
        else if (postViewModel.posts.isEmpty)
          _buildEmptyState('Chưa có bài viết nào.')
        else
          _buildPostsList(postViewModel.posts),
      ],
    );
  }

  Widget _buildPostsList(List<PostModel> posts) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return PostCard(post: post);
      },
      separatorBuilder: (_, __) => const Divider(),
    );
  }

  void _openEditDialog(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (context) {
        return EditProfileDialog(
            user: user, cloudinaryService: _cloudinaryService);
      },
    );
  }
}
