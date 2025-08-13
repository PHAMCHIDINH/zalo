import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String content;
  final String? imageUrl; // Nullable
  final String? videoUrl; // Nullable
  final String userId;
  final String userName;
  final String userAvatar;
  int likes;
  int comments;
  final List<String> likedUserIds;
  final List<Map<String, dynamic>> commentsList; // List of comments
  final DateTime createdAt;

  PostModel({
    required this.id,
    required this.content,
    this.imageUrl, // Nullable
    this.videoUrl, // Nullable
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.likes,
    required this.comments,
    required this.likedUserIds,
    required this.commentsList,
    required this.createdAt,
  });

  // Factory constructor to create PostModel from Firestore document
  factory PostModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return PostModel(
      id: doc.id,
      content: data['content'] ?? '',
      imageUrl: data['imageUrl'], // Nullable
      videoUrl: data['videoUrl'], // Nullable
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userAvatar: data['userAvatar'] ?? '',
      likes: data['likes'] ?? 0,
      comments: data['comments'] ?? 0,
      likedUserIds: List<String>.from(data['likedUserIds'] ?? []),
      commentsList: List<Map<String, dynamic>>.from(data['commentsList'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Method to copy PostModel with updated values
  PostModel copyWith({
    String? id,
    String? content,
    String? imageUrl,
    String? videoUrl,
    String? userId,
    String? userName,
    String? userAvatar,
    int? likes,
    int? comments,
    List<String>? likedUserIds,
    List<Map<String, dynamic>>? commentsList,
    DateTime? createdAt,
  }) {
    return PostModel(
      id: id ?? this.id,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      likedUserIds: likedUserIds ?? this.likedUserIds,
      commentsList: commentsList ?? this.commentsList,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Method to convert PostModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'content': content,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'likes': likes,
      'comments': comments,
      'likedUserIds': likedUserIds,
      'commentsList': commentsList,
      'createdAt': createdAt,
    };
  }
}
