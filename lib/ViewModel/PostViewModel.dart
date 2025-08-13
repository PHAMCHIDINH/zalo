import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zalo/Service/PostService.dart';
import 'package:zalo/Model/PostModel.dart';
import 'package:flutter/material.dart';

class PostViewModel extends ChangeNotifier {
  final PostService _postService = PostService();
  List<PostModel> _posts = []; // Danh sách bài viết
  List<PostModel> get posts => _posts;

  bool _isLoading = false; // Trạng thái đang tải
  bool get isLoading => _isLoading;

  String? _errorMessage; // Lỗi khi thao tác
  String? get errorMessage => _errorMessage;
// Stream của danh sách bình luận
  final Stream<List<Map<String, dynamic>>> _commentsList =
      const Stream.empty(); // Danh sách bình luận
  Stream<List<Map<String, dynamic>>> get commentsList => _commentsList;

  // Stream của bài viết
  late final Stream<List<PostModel>> _postsStream;
  Stream<List<PostModel>> get postsStream => _postsStream;
  // Hàm xử lý lỗi chung cho cả ứng dụng
  void _setError(String message) {
    _errorMessage = message; // Cập nhật thông báo lỗi
    _isLoading = false; // Dừng trạng thái tải
    notifyListeners(); // Thông báo cho UI cập nhật lại
  }

  // Xóa thông báo lỗi hiện tại
  void _clearError() {
    _errorMessage = null;
  }

  // Cập nhật trạng thái tải
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); // Thông báo UI cập nhật trạng thái
  }

// Stream lấy danh sách bài viết
  Stream<List<PostModel>> getPostsStream() {
    return _postService.getPostsStream();
  }

  // Tạo bài viết mới
  Future<void> createPost(String content,
      {File? imageFile, File? videoFile}) async {
    _setLoading(true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _setError(
            'User not authenticated'); // Kiểm tra nếu người dùng chưa đăng nhập
        return;
      }

      // Gọi dịch vụ tạo bài viết mới
      await _postService.createPost(content,
          imageFile: imageFile, videoFile: videoFile);

      await loadPosts(); // Tải lại danh sách bài viết sau khi tạo

      _clearError();
    } catch (e) {
      _setError('Error creating post: $e'); // Xử lý lỗi khi tạo bài viết
    } finally {
      _setLoading(false);
    }
  }

  // Lấy danh sách bài viết từ Firestore
  Future<void> loadPosts() async {
    _setLoading(true);
    try {
      _posts = await _postService.getPosts(); // Lấy bài viết từ dịch vụ
    } catch (e) {
      _setError('Error loading posts: $e'); // Xử lý lỗi khi lấy bài viết
    } finally {
      _setLoading(false);
    }
  }

// lấy danh sách bài viết từ Firestore theo ID người dùng
  Future<void> loadPostsByUserId(String userId) async {
    _setLoading(true);
    try {
      _posts = await _postService.getPostsByUserId(userId);
    } catch (e) {
      _setError('Error loading posts: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Thích bài viết
  Future<void> likePost(String postId) async {
    _setLoading(true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _setError(
            'User not authenticated'); // Kiểm tra nếu người dùng chưa đăng nhập
        return;
      }

      // Gọi dịch vụ like bài viết
      await _postService.likePost(postId);

      // Cập nhật danh sách bài viết
      final index = _posts.indexWhere((post) => post.id == postId);
      if (index == -1) {
        _setError('Post not found');
        return;
      }

      // Cập nhật số lượng like
      _posts[index].likes += 1;
      _posts[index]
          .likedUserIds
          .add(user.uid); // Thêm id người dùng vào danh sách đã like

      // Cập nhật UI
      notifyListeners();
    } catch (e) {
      _setError('Failed to like post: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Bỏ thích bài viết
  Future<void> unlikePost(String postId) async {
    _setLoading(true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _setError(
            'User not authenticated'); // Kiểm tra nếu người dùng chưa đăng nhập
        return;
      }

      // Gọi dịch vụ unlike bài viết
      await _postService.unlikePost(postId);

      // Cập nhật danh sách bài viết
      final index = _posts.indexWhere((post) => post.id == postId);
      if (index == -1) {
        _setError('Post not found');
        return;
      }

      // Cập nhật số lượng like
      _posts[index].likes -= 1;
      _posts[index]
          .likedUserIds
          .remove(user.uid); // Xóa id người dùng khỏi danh sách đã like

      // Cập nhật UI
      notifyListeners();
    } catch (e) {
      _setError('Failed to unlike post: $e');
    } finally {
      _setLoading(false);
    }
  }

// xóa bài viết
  Future<void> deletePost(String postId) async {
    _setLoading(true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _setError(
            'User not authenticated'); // Kiểm tra nếu người dùng chưa đăng nhập
        return;
      }

      // Gọi dịch vụ xóa bài viết
      await _postService.deletePost(postId);

      // Cập nhật lại danh sách bài viết mà không cần load lại tất cả bài viết
      _posts.removeWhere((p) => p.id == postId);
      notifyListeners(); // Cập nhật UI sau khi xóa bài viết
    } catch (e) {
      _setError('Failed to delete post: $e'); // Xử lý lỗi khi xóa bài viết
    } finally {
      _setLoading(false);
    }
  }

// cập nhật bài viết
  Future<void> updatePost(PostModel updatedPost) async {
    _setLoading(true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _setError(
            'User not authenticated'); // Kiểm tra nếu người dùng chưa đăng nhập
        return;
      }

      // Gọi dịch vụ cập nhật bài viết
      await _postService.updatePost(updatedPost);

      // Cập nhật lại danh sách bài viết mà không cần load lại tất cả bài viết
      final index = _posts.indexWhere((p) => p.id == updatedPost.id);
      if (index != -1) {
        _posts[index] = updatedPost;
        notifyListeners(); // Cập nhật UI sau khi cập nhật bài viết
      }
    } catch (e) {
      _setError('Failed to update post: $e'); // Xử lý lỗi khi cập nhật bài viết
    } finally {
      _setLoading(false);
    }
  }

  // Stream lấy danh sách bình luận
  Stream<List<Map<String, dynamic>>> getComments(String postId) {
    return _postService.getComments(postId);
  }

  // Thêm bình luận vào bài viết
  Future<void> commentPost(String postId, String comment) async {
    await _postService.commentPost(postId, comment);
    notifyListeners(); // Cập nhật UI sau khi thêm bình luận
  }

  // Xóa bình luận khỏi bài viết
  Future<void> deleteComment(String postId, String commentId) async {
    await _postService.deleteComment(postId, commentId);
    notifyListeners(); // Cập nhật UI sau khi xóa bình luận
  }
}
