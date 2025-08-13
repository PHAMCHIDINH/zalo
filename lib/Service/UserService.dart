import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:zalo/Model/UserModel.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String usersCollection = 'users';
  static const String friendsField = 'friends';
  static const String sentRequestsField = 'friendRequestsSent';
  static const String receivedRequestsField = 'friendRequestsReceived';

  // Lấy thông tin người dùng theo UID
  Future<UserModel?> getUserByUid(String? uid) async {
    if (uid == null || uid.isEmpty) {
      debugPrint('No user UID provided.');
      return null;
    }

    try {
      final docSnapshot =
          await _firestore.collection(usersCollection).doc(uid).get();
      if (docSnapshot.exists) {
        return UserModel.fromDocument(docSnapshot);
      } else {
        debugPrint('User with UID $uid not found.');
        return null;
      }
    } catch (e) {
      debugPrint('Error fetching user by UID: $e');
      return null;
    }
  }

  // Tạo hoặc cập nhật thông tin người dùng
  Future<void> createOrUpdateUser(UserModel user) async {
    try {
      await _firestore
          .collection(usersCollection)
          .doc(user.uid)
          .set(user.toMap(), SetOptions(merge: true));
      debugPrint('User ${user.uid} created/updated successfully.');
    } catch (e) {
      debugPrint('Error creating/updating user: $e');
    }
  }

  // Xóa người dùng theo UID
  Future<void> deleteUser(String uid) async {
    if (uid.isEmpty) {
      debugPrint('User UID is empty.');
      return;
    }

    try {
      await _firestore.collection(usersCollection).doc(uid).delete();
      debugPrint('User with UID $uid deleted successfully.');
    } catch (e) {
      debugPrint('Error deleting user: $e');
    }
  }

  // Lấy danh sách tất cả người dùng
  Future<List<UserModel>> getAllUsers() async {
    try {
      final querySnapshot = await _firestore.collection(usersCollection).get();
      return querySnapshot.docs
          .map((doc) => UserModel.fromDocument(doc))
          .toList();
    } catch (e) {
      debugPrint('Error fetching all users: $e');
      return [];
    }
  }

  // Gửi yêu cầu kết bạn
  Future<void> sendFriendRequest(String senderUid, String receiverUid) async {
    try {
      await _firestore.collection(usersCollection).doc(senderUid).update({
        sentRequestsField: FieldValue.arrayUnion([receiverUid])
      });
      await _firestore.collection(usersCollection).doc(receiverUid).update({
        receivedRequestsField: FieldValue.arrayUnion([senderUid])
      });
      debugPrint('Friend request sent from $senderUid to $receiverUid.');
    } catch (e) {
      debugPrint('Error sending friend request: $e');
    }
  }

  // Hủy yêu cầu kết bạn
  Future<void> cancelFriendRequest(String senderUid, String receiverUid) async {
    try {
      await _firestore.collection(usersCollection).doc(senderUid).update({
        sentRequestsField: FieldValue.arrayRemove([receiverUid])
      });
      await _firestore.collection(usersCollection).doc(receiverUid).update({
        receivedRequestsField: FieldValue.arrayRemove([senderUid])
      });
      debugPrint('Friend request from $senderUid to $receiverUid canceled.');
    } catch (e) {
      debugPrint('Error canceling friend request: $e');
    }
  }

  // Chấp nhận yêu cầu kết bạn
  Future<void> acceptFriendRequest(String receiverUid, String senderUid) async {
    try {
      await _firestore.collection(usersCollection).doc(receiverUid).update({
        receivedRequestsField: FieldValue.arrayRemove([senderUid]),
        friendsField: FieldValue.arrayUnion([senderUid])
      });
      await _firestore.collection(usersCollection).doc(senderUid).update({
        sentRequestsField: FieldValue.arrayRemove([receiverUid]),
        friendsField: FieldValue.arrayUnion([receiverUid])
      });
      debugPrint('Friend request from $senderUid accepted by $receiverUid.');
    } catch (e) {
      debugPrint('Error accepting friend request: $e');
    }
  }

  // Từ chối yêu cầu kết bạn
  Future<void> rejectFriendRequest(String receiverUid, String senderUid) async {
    try {
      await _firestore.collection(usersCollection).doc(receiverUid).update({
        receivedRequestsField: FieldValue.arrayRemove([senderUid])
      });
      await _firestore.collection(usersCollection).doc(senderUid).update({
        sentRequestsField: FieldValue.arrayRemove([receiverUid])
      });
      debugPrint('Friend request from $senderUid rejected by $receiverUid.');
    } catch (e) {
      debugPrint('Error rejecting friend request: $e');
    }
  }

  // Hủy kết bạn
  Future<void> unfriend(String uid1, String uid2) async {
    try {
      await _firestore.collection(usersCollection).doc(uid1).update({
        friendsField: FieldValue.arrayRemove([uid2])
      });
      await _firestore.collection(usersCollection).doc(uid2).update({
        friendsField: FieldValue.arrayRemove([uid1])
      });
      debugPrint('Users $uid1 and $uid2 are no longer friends.');
    } catch (e) {
      debugPrint('Error unfriending: $e');
    }
  }

  //tìm kiếm người dùng
  Stream<List<UserModel>> searchUsersStream(String query) {
    if (query.isEmpty) {
      return Stream.value([]); // Trả về Stream rỗng khi từ khóa rỗng
    }

    try {
      final stream = _firestore.collection(usersCollection).snapshots();

      return stream.map((snapshot) {
        final allUsers =
            snapshot.docs.map((doc) => UserModel.fromDocument(doc)).toList();
        return allUsers
            .where(
                (user) => user.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    } catch (e) {
      debugPrint('Error fetching search stream: $e');
      return Stream.value([]); // Trả về Stream rỗng trong trường hợp lỗi
    }
  }
}
