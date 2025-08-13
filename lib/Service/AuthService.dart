import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:zalo/Model/UserModel.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Tạo email từ số điện thoại
  String _generateEmail(String phoneNumber) => '$phoneNumber@chidinh.com';

  // Lưu thông tin người dùng vào Firestore
  Future<void> _saveUserToFirestore(UserModel user) async {
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': user.name,
      'phone': user.phone,
      'avatarUrl': user.avatarUrl,
    });
  }

  // Đăng ký người dùng
  Future<User?> signUp(String name, String phoneNumber, String password) async {
    try {
      final email = _generateEmail(phoneNumber);
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        final newUser = UserModel(
          uid: user.uid,
          name: name,
          phone: phoneNumber,
          avatarUrl: '', // Avatar mặc định
          bio: '', // Bio mặc định
        );

        await _saveUserToFirestore(newUser);
      }

      return user;
    } catch (e) {
      print("Error during signUp: $e");
      rethrow;
    }
  }

  // Đăng nhập người dùng
  Future<User?> signIn(String phoneNumber, String password) async {
    try {
      final email = _generateEmail(phoneNumber);
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } catch (e) {
      print("Error during signIn: $e");
      rethrow;
    }
  }

  // Đăng nhập và lấy thông tin chi tiết
  Future<UserModel?> signInWithDetails(
      String phoneNumber, String password) async {
    try {
      final email = _generateEmail(phoneNumber);
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        final docSnapshot =
            await _firestore.collection('users').doc(user.uid).get();

        if (docSnapshot.exists) {
          final data = docSnapshot.data() as Map<String, dynamic>;
          return UserModel(
            uid: data['uid'],
            name: data['name'],
            phone: data['phone'],
            avatarUrl: data['avatarUrl'],
            bio: data['bio'],
          );
        }
      }
      return null;
    } catch (e) {
      print("Error during signInWithDetails: $e");
      rethrow;
    }
  }

  // Đăng xuất
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      print("Error during signOut: $e");
      rethrow;
    }
  }

  // Lấy thông tin người dùng hiện tại
  User? getCurrentUser() => _firebaseAuth.currentUser;
}
