import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String uid; // ID của người dùng (Firestore document ID)
  String name; // Tên của người dùng
  String phone; // Số điện thoại của người dùng
  String avatarUrl; // URL hình đại diện
  String bio; // Tiểu sử
  List<String> friends; // Danh sách bạn bè
  List<String> friendRequestsSent; // Lời mời kết bạn đã gửi
  List<String> friendRequestsReceived; // Lời mời kết bạn đã nhận

  UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.avatarUrl,
    required this.bio,
    this.friends = const [], // Danh sách bạn bè mặc định là rỗng
    this.friendRequestsSent = const [], // Danh sách mặc định là rỗng
    this.friendRequestsReceived = const [], // Danh sách mặc định là rỗng
  });

  /// Tạo đối tượng UserModel từ một tài liệu Firestore
  factory UserModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return UserModel(
      uid: doc.id, // Sử dụng ID của tài liệu làm UID
      name: data['name'] ?? 'Unknown',
      phone: data['phone'] ?? '',
      avatarUrl: data['avatarUrl'] ?? '',
      bio: data['bio'] ?? 'No bio available',
      friends: List<String>.from(
          data['friends'] ?? []), // Chuyển đổi sang List<String>
      friendRequestsSent:
          List<String>.from(data['friendRequestsSent'] ?? []), // Tương tự
      friendRequestsReceived:
          List<String>.from(data['friendRequestsReceived'] ?? []), // Tương tự
    );
  }

  /// Chuyển đổi UserModel thành Map để lưu vào Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'friends': friends, // Lưu danh sách bạn bè
      'friendRequestsSent': friendRequestsSent, // Lưu danh sách đã gửi
      'friendRequestsReceived': friendRequestsReceived, // Lưu danh sách đã nhận
    };
  }
}
