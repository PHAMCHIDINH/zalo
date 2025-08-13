import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:zalo/Service/AuthService.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authModel = AuthService();
  bool isLoading = false;
  String errorMessage = '';

  // Đăng ký người dùng
  Future<bool> signUp(String name, String email, String password) async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();
    try {
      await _authModel.signUp(name, email, password);
      isLoading = false;
      notifyListeners();
      return true; // Trả về true nếu đăng ký thành công
    } on FirebaseAuthException catch (e) {
      _handleAuthException(e);
      return false; // Trả về false nếu có lỗi
    } catch (e) {
      errorMessage = 'Đã xảy ra lỗi không xác định: ${e.toString()}';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Đăng nhập người dùng
  Future<bool> signIn(String email, String password) async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();
    try {
      await _authModel.signIn(email, password);
      isLoading = false;
      notifyListeners();
      return true; // Trả về true nếu đăng nhập thành công
    } on FirebaseAuthException catch (e) {
      _handleAuthException(e);
      return false; // Trả về false nếu có lỗi
    } catch (e) {
      errorMessage = 'Đã xảy ra lỗi không xác định: ${e.toString()}';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Hàm xử lý lỗi FirebaseAuthException
  void _handleAuthException(FirebaseAuthException e) {
    if (e.code == 'email-already-in-use') {
      errorMessage = 'Email đã được sử dụng. Vui lòng thử email khác.';
    } else if (e.code == 'weak-password') {
      errorMessage = 'Mật khẩu quá yếu. Vui lòng nhập mật khẩu mạnh hơn.';
    } else if (e.code == 'invalid-email') {
      errorMessage = 'Email không hợp lệ. Vui lòng kiểm tra lại.';
    } else if (e.code == 'user-not-found') {
      errorMessage = 'Người dùng không tồn tại. Vui lòng kiểm tra lại.';
    } else if (e.code == 'wrong-password') {
      errorMessage = 'Sai mật khẩu. Vui lòng thử lại.';
    } else {
      errorMessage = 'Lỗi xác thực: ${e.message}';
    }
    isLoading = false;
    notifyListeners();
  }

  // Đăng xuất người dùng
  Future<void> signOut() async {
    await _authModel.signOut();
    notifyListeners();
  }

  // Kiểm tra người dùng đã đăng nhập chưa
  bool isLoggedIn() {
    return _authModel.getCurrentUser() != null;
  }
}
