import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zalo/Model/PostModel.dart';
import 'package:zalo/Service/CloudinaryService.dart';

class PostService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CloudinaryService _cloudinaryService = CloudinaryService();

  // Tạo bài viết với ảnh và/hoặc video
  Future<void> createPost(String content,
      {File? imageFile, File? videoFile}) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Lấy thông tin người dùng từ Firestore
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) throw Exception('User data not found in Firestore');
      final userData = userDoc.data()!;

      String? imageUrl;
      String? videoUrl;

      // Upload image if provided
      if (imageFile != null) {
        imageUrl = await _cloudinaryService.uploadImage(imageFile);
        if (imageUrl == null) throw Exception('Failed to upload image');
      }

      // Upload video if provided
      if (videoFile != null) {
        videoUrl = await _cloudinaryService.uploadVideo(videoFile);
        if (videoUrl == null) throw Exception('Failed to upload video');
      }

      final post = PostModel(
        id: '', // Empty id initially; will be updated after creation
        content: content,
        imageUrl: imageUrl ?? '',
        videoUrl: videoUrl ?? '',
        userId: user.uid,
        userName: userData['name'] ?? 'Anonymous',
        userAvatar: userData['avatarUrl'] ?? '',
        likes: 0,
        comments: 0,
        likedUserIds: [],
        createdAt: DateTime.now(),
        commentsList: [],
      );

      // Save post to Firestore and update 'id' after saving
      final docRef = await _firestore.collection('posts').add(post.toMap());
      await docRef.update({'id': docRef.id}); // Update id in the document
    } catch (e) {
      print('Error creating post: $e');
      rethrow;
    }
  }

  // Hàm lấy danh sách bài viết từ Firestore
  Future<List<PostModel>> getPosts() async {
    try {
      // Truy vấn tất cả bài viết từ Firestore, sắp xếp theo thời gian tạo
      final querySnapshot = await _firestore
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .get();

      // Chuyển dữ liệu từ Firestore thành danh sách các đối tượng PostModel
      return querySnapshot.docs.map((doc) {
        return PostModel.fromDocument(doc);
      }).toList();
    } catch (e) {
      print('Error fetching posts: $e');
      rethrow; // Ném lại lỗi để có thể xử lý ở nơi gọi phương thức này
    }
  }

  // lấy danh sách bài viết stream từ Firestore
  Stream<List<PostModel>> getPostsStream() {
    try {
      // Lắng nghe sự thay đổi từ Firestore, sắp xếp theo thời gian tạo
      final snapshots = _firestore
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .snapshots();

      // Chuyển đổi dữ liệu Firestore thành Stream<List<PostModel>>
      return snapshots.map((querySnapshot) {
        return querySnapshot.docs
            .map((doc) {
              try {
                return PostModel.fromDocument(
                    doc); // Chuyển đổi tài liệu thành PostModel
              } catch (e) {
                print('Error parsing post document ID: ${doc.id}, Error: $e');
                return null; // Bỏ qua tài liệu không hợp lệ
              }
            })
            .whereType<PostModel>()
            .toList(); // Loại bỏ null
      });
    } catch (e) {
      print('Error creating posts stream: $e');
      return Stream.error(e); // Trả về Stream lỗi
    }
  }

// hàm lấy bài viết theo id
  Future<PostModel> getPostById(String postId) async {
    try {
      final docSnapshot =
          await _firestore.collection('posts').doc(postId).get();
      if (!docSnapshot.exists) throw Exception('Post not found');

      return PostModel.fromDocument(docSnapshot);
    } catch (e) {
      print('Error fetching post: $e');
      rethrow;
    }
  }

// hàm lấy danh sách bài viết từ Firestore theo userId
  Future<List<PostModel>> getPostsByUserId(String userId) async {
    try {
      // Truy vấn tất cả bài viết từ Firestore, sắp xếp theo thời gian tạo
      final querySnapshot = await _firestore
          .collection('posts')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      // Chuyển dữ liệu từ Firestore thành danh sách các đối tượng PostModel
      return querySnapshot.docs.map((doc) {
        return PostModel.fromDocument(doc);
      }).toList();
    } catch (e) {
      print('Error fetching posts: $e');
      rethrow; // Ném lại lỗi để có thể xử lý ở nơi gọi phương thức này
    }
  }

  // Thích bài viết
  Future<void> likePost(String postId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    try {
      final postRef = _firestore.collection('posts').doc(postId);
      final postSnapshot = await postRef.get();

      if (!postSnapshot.exists) throw Exception('Post not found');

      final post = PostModel.fromDocument(postSnapshot);
      final likedUserIds = List<String>.from(post.likedUserIds);

      // Nếu người dùng chưa like, thì thích bài viết
      if (!likedUserIds.contains(user.uid)) {
        likedUserIds.add(user.uid);
        post.likes++; // Tăng số lượt thích
      } else {
        throw Exception('User has already liked this post');
      }

      // Cập nhật Firestore
      await postRef.update({
        'likes': post.likes,
        'likedUserIds': likedUserIds,
      });
    } catch (e) {
      print('Error liking post: $e');
      rethrow;
    }
  }

  // Bỏ thích bài viết
  Future<void> unlikePost(String postId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    try {
      final postRef = _firestore.collection('posts').doc(postId);
      final postSnapshot = await postRef.get();

      if (!postSnapshot.exists) throw Exception('Post not found');

      final post = PostModel.fromDocument(postSnapshot);
      final likedUserIds = List<String>.from(post.likedUserIds);

      // Nếu người dùng đã like, thì bỏ thích bài viết
      if (likedUserIds.contains(user.uid)) {
        likedUserIds.remove(user.uid);
        post.likes--; // Giảm số lượt thích
      } else {
        throw Exception('User has not liked this post yet');
      }

      // Cập nhật Firestore
      await postRef.update({
        'likes': post.likes,
        'likedUserIds': likedUserIds,
      });
    } catch (e) {
      print('Error unliking post: $e');
      rethrow;
    }
  }

// hàm xóa post
  Future<void> deletePost(String postId) async {
    try {
      final postRef = _firestore.collection('posts').doc(postId);
      final postSnapshot = await postRef.get();
      if (!postSnapshot.exists) throw Exception('Post not found');

      // Xóa ảnh và video trên Cloudinary
      final post = PostModel.fromDocument(postSnapshot);

      if (post.imageUrl != null && post.imageUrl!.isNotEmpty) {
        await _cloudinaryService.deleteImage(post.imageUrl!);
      }

      if (post.videoUrl != null && post.videoUrl!.isNotEmpty) {
        await _cloudinaryService.deleteVideo(post.videoUrl!);
      }

      // Xóa bài viết trên Firestore
      await postRef.delete();
    } catch (e) {
      print('Error deleting post: $e');
      rethrow;
    }
  }

// hàm cập nhật bài viết
  Future<void> updatePost(PostModel post) async {
    try {
      final postRef = _firestore.collection('posts').doc(post.id);
      final postSnapshot = await postRef.get();
      if (!postSnapshot.exists) throw Exception('Post not found');

      // Cập nhật bài viết trên Firestore
      await postRef.update(post.toMap());
    } catch (e) {
      print('Error updating post: $e');
      rethrow;
    }
  }

  Stream<List<Map<String, dynamic>>> getComments(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .asyncMap((snapshot) async {
      try {
        // Lấy danh sách userId từ tất cả bình luận
        final userIds =
            snapshot.docs.map((doc) => doc['userId'] as String).toSet();

        // Lấy thông tin tất cả người dùng cùng một lúc
        final usersSnapshot = await _firestore
            .collection('users')
            .where(FieldPath.documentId, whereIn: userIds.toList())
            .get();

        // Tạo map từ userId -> user thông tin để truy cập nhanh
        final userMap = {
          for (var doc in usersSnapshot.docs) doc.id: doc.data()
        };

        // Tạo danh sách bình luận với thông tin người dùng
        final commentList = snapshot.docs.map((doc) {
          final commentData = doc.data();
          final userId = commentData['userId'];
          final userInfo = userMap[userId];

          return {
            'id': doc.id,
            'userId': userId,
            'username': userInfo?['name'] ?? 'Ẩn danh',
            'avatarUrl': userInfo?['avatarUrl'] ?? '',
            'content': commentData['content'],
            'timestamp': commentData['timestamp'],
          };
        }).toList();

        return commentList;
      } catch (e) {
        print("Error fetching comments: $e");
        return []; // Trả về danh sách rỗng trong trường hợp lỗi
      }
    });
  }

  Future<void> commentPost(String postId, String comment) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      final postRef = _firestore.collection('posts').doc(postId);
      final commentData = {
        //id của bình luận

        'userId': userDoc['uid'] ?? '',
        'username': userDoc['name'] ??
            'Ẩn danh', // Changed from 'userName' to 'username'
        'avatarUrl': userDoc['avatarUrl'] ??
            '', // Changed from 'userAvatar' to 'avatarUrl'
        'content': comment,
        'timestamp': FieldValue.serverTimestamp(),
      };

      // Thêm bình luận vào bài viết
      await postRef.collection('comments').add(commentData);

      // Cập nhật số lượng bình luận
      await postRef.update({
        'comments': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error adding comment: $e');
      rethrow;
    }
  }

// Xóa bình luận và cập nhật số lượng bình luận trong bài viết
  Future<void> deleteComment(String postId, String commentId) async {
    try {
      final postRef = _firestore.collection('posts').doc(postId);

      // Xóa bình luận khỏi Firestore
      await postRef.collection('comments').doc(commentId).delete();

      // Cập nhật số lượng bình luận
      await postRef.update({
        'comments': FieldValue.increment(-1),
      });
    } catch (e) {
      print('Error deleting comment: $e');
      rethrow;
    }
  }
}
