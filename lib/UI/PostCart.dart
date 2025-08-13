import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:zalo/Model/PostModel.dart';
import 'package:provider/provider.dart';
import 'package:zalo/UI/edit_post_dialog.dart';
import 'package:zalo/View/UserProfileScreen.dart';
import 'package:zalo/ViewModel/PostViewModel.dart';

class PostCard extends StatefulWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  _PostCardState createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  VideoPlayerController? _videoController; // Chuyển sang nullable
  final TextEditingController _commentController = TextEditingController();
  final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    // Kiểm tra video URL và chỉ khởi tạo controller nếu có video
    if (widget.post.videoUrl != null && widget.post.videoUrl!.isNotEmpty) {
      // Thay đổi thành VideoPlayerController.networkUrl và chuyển đổi String thành Uri
      _videoController =
          VideoPlayerController.networkUrl(Uri.parse(widget.post.videoUrl!))
            ..initialize().then((_) {
              if (mounted) {
                // Dùng addPostFrameCallback để đảm bảo setState được gọi sau khi widget đã xây dựng xong
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  setState(() {}); // Cập nhật trạng thái khi video đã khởi tạo
                });
              }
            });
    }
  }

  @override
  void dispose() {
    // Kiểm tra nếu _videoController không null trước khi dispose
    _videoController?.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUserInfo(),
            const SizedBox(height: 10),
            _buildPostContent(),
            const SizedBox(height: 10),
            if (widget.post.imageUrl != null &&
                    widget.post.imageUrl!.isNotEmpty ||
                widget.post.videoUrl != null &&
                    widget.post.videoUrl!.isNotEmpty)
              _buildMediaContent(),
            const SizedBox(height: 10),
            _buildPlayPauseButton(),
            const SizedBox(height: 10),
            _buildLikesAndComments(),
          ],
        ),
      ),
    );
  }

  // User Info (Avatar and Name)
  Widget _buildUserInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      UserProfileScreen(userId: widget.post.userId),
                ),
              );
            },
            child: CircleAvatar(
              backgroundImage: widget.post.userAvatar.isNotEmpty
                  ? NetworkImage(widget.post.userAvatar)
                  : null,
              radius: 20,
              child: widget.post.userAvatar.isEmpty
                  ? const Icon(Icons.person)
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.post.userName,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${widget.post.createdAt.day}/${widget.post.createdAt.month}/${widget.post.createdAt.year}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          if (widget.post.userId == currentUserId)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') {
                  _confirmDeletePost();
                } else if (value == 'edit') {
                  showDialog(
                    context: context,
                    builder: (context) => EditPostDialog(post: widget.post),
                  );
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Text('Chỉnh sửa'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Xóa'),
                ),
              ],
              icon: const Icon(Icons.more_vert),
            ),
        ],
      ),
    );
  }

  // Post content text
  Widget _buildPostContent() {
    return Text(
      widget.post.content,
      style: const TextStyle(fontSize: 14),
    );
  }

  // Hiển thị media (video hoặc hình ảnh)
  Widget _buildMediaContent() {
    if (widget.post.imageUrl != null && widget.post.imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(widget.post.imageUrl!),
      );
    } else if (_videoController != null &&
        _videoController!.value.isInitialized) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        ),
      );
    } else {
      return const Center(child: CircularProgressIndicator());
    }
  }

  // Nút Play/Pause cho video
  Widget _buildPlayPauseButton() {
    if (_videoController != null && _videoController!.value.isInitialized) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(
              _videoController!.value.isPlaying
                  ? Icons.pause
                  : Icons.play_arrow,
            ),
            onPressed: () {
              setState(() {
                if (_videoController!.value.isPlaying) {
                  _videoController!.pause();
                } else {
                  _videoController!.play();
                }
              });
            },
          ),
        ],
      );
    }
    return const SizedBox
        .shrink(); // Không hiển thị nút nếu video chưa được khởi tạo
  }

  // Nút thích và bình luận
  Widget _buildLikesAndComments() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildLikeButton(),
          _buildCommentButton(),
        ],
      ),
    );
  }

  // Nút thích
  Widget _buildLikeButton() {
    bool isLiked = widget.post.likedUserIds.contains(currentUserId);
    return GestureDetector(
      onTap: () {
        if (isLiked) {
          context.read<PostViewModel>().unlikePost(widget.post.id);
        } else {
          context.read<PostViewModel>().likePost(widget.post.id);
        }
      },
      child: Row(
        children: [
          Icon(
            Icons.favorite,
            size: 20,
            color: isLiked ? Colors.red : Colors.black,
          ),
          const SizedBox(width: 4),
          Text('${widget.post.likes} Lượt thích'),
        ],
      ),
    );
  }

  // Nút bình luận
  Widget _buildCommentButton() {
    return GestureDetector(
      onTap: () => _showCommentBottomSheet(context),
      child: Row(
        children: [
          const Icon(Icons.comment, size: 20, color: Colors.grey),
          const SizedBox(width: 4),
          Text('${widget.post.comments} Bình luận'),
        ],
      ),
    );
  }

  // Hiển thị bottom sheet để bình luận
  void _showCommentBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Quan trọng khi hiển thị nhiều nội dung
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          expand: false,
          maxChildSize: 0.8,
          minChildSize: 0.4,
          initialChildSize: 0.6,
          builder: (_, scrollController) {
            return Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                children: [
                  // Thanh tiêu đề và nút đóng
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Bình luận',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Input field để thêm bình luận
                  _buildCommentInputField(),
                  const SizedBox(height: 10),
                  // Hiển thị danh sách bình luận
                  Expanded(
                    child: StreamBuilder<List<Map<String, dynamic>>>(
                      stream: context
                          .read<PostViewModel>()
                          .getComments(widget.post.id),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return const Center(child: Text('Có lỗi xảy ra!'));
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return const Center(
                              child: Text('Chưa có bình luận nào.'));
                        } else {
                          final comments = snapshot.data!;
                          return ListView.builder(
                            controller:
                                scrollController, // Tích hợp scroll controller
                            itemCount: comments.length,
                            itemBuilder: (context, index) {
                              final comment = comments[index];
                              bool canDelete =
                                  comment['userId'] == currentUserId ||
                                      widget.post.userId == currentUserId;
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundImage:
                                        comment['avatarUrl'].isNotEmpty
                                            ? NetworkImage(comment['avatarUrl'])
                                            : const AssetImage(
                                                    'assets/images/user.png')
                                                as ImageProvider,
                                  ),
                                  title: Text(
                                    comment['username'],
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(comment['content']),
                                  trailing: canDelete
                                      ? IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.red),
                                          onPressed: () =>
                                              _confirmDeleteComment(
                                                  comment['id']),
                                        )
                                      : null,
                                ),
                              );
                            },
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Xác nhận xóa bình luận
  void _confirmDeleteComment(String commentId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận'),
          content: const Text('Bạn có chắc chắn muốn xóa bình luận này?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                context
                    .read<PostViewModel>()
                    .deleteComment(widget.post.id, commentId);
                Navigator.pop(context); // Đóng dialog
              },
              child: const Text('Xóa', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

//xác nhận xóa bài viết
  void _confirmDeletePost() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận'),
          content: const Text('Bạn có chắc chắn muốn xóa bài viết này?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                context.read<PostViewModel>().deletePost(widget.post.id);
                Navigator.pop(context); // Đóng dialog
              },
              child: const Text('Xóa', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // Comment input field
  Widget _buildCommentInputField() {
    return TextField(
      controller: _commentController,
      autofocus: true,
      decoration: InputDecoration(
        hintText: 'Viết bình luận...',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        suffixIcon: IconButton(
          icon: const Icon(Icons.send),
          onPressed: () async {
            final comment = _commentController.text.trim();
            if (comment.isNotEmpty) {
              await context
                  .read<PostViewModel>()
                  .commentPost(widget.post.id, comment);
              if (mounted) {
                // Kiểm tra nếu widget vẫn còn tồn tại
                _commentController.clear(); // Clear input after posting
              }
            }
          },
        ),
      ),
    );
  }
}
