import 'package:flutter/material.dart';
import 'package:zalo/Model/UserModel.dart';
import 'package:zalo/Service/UserService.dart';

class UserViewModel extends ChangeNotifier {
  final UserService _userService = UserService();

  UserModel? _user;
  UserModel? get user => _user;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Thiết lập trạng thái tải
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Thiết lập lỗi
  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  // Lấy thông tin người dùng hiện tại
  Future<void> loadUser(String uid) async {
    if (uid.isEmpty) {
      _setError("UID không hợp lệ.");
      return;
    }

    _setLoading(true);
    try {
      final userData = await _userService.getUserByUid(uid);
      if (userData != null) {
        _user = userData;
        _setError(null);
      } else {
        _setError("Người dùng không tồn tại.");
      }
    } catch (e) {
      _setError("Lỗi khi tải thông tin người dùng: $e");
    } finally {
      _setLoading(false);
    }
  }

  // Cập nhật thông tin người dùng
  Future<void> updateUser(UserModel updatedUser) async {
    _setLoading(true);
    try {
      await _userService.createOrUpdateUser(updatedUser);
      _user = updatedUser;
      _setError(null);
    } catch (e) {
      _setError("Lỗi khi cập nhật thông tin người dùng: $e");
    } finally {
      _setLoading(false);
    }
  }

  // Lấy danh sách người dùng
  Future<List<UserModel>> loadAllUsers() async {
    _setLoading(true);
    List<UserModel> users = [];
    try {
      users = await _userService.getAllUsers();
      if (users.isNotEmpty) {
        _setError(null);
      } else {
        _setError("Không có người dùng nào.");
      }
    } catch (e) {
      _setError("Lỗi khi tải danh sách người dùng: $e");
    } finally {
      _setLoading(false);
    }
    return users;
  }

  // Gửi yêu cầu kết bạn
  Future<void> sendFriendRequest(
      String currentUserId, String friendUserId) async {
    if (currentUserId.isEmpty || friendUserId.isEmpty) {
      _setError("UID người dùng không hợp lệ.");
      return;
    }

    _setLoading(true);
    try {
      await _userService.sendFriendRequest(currentUserId, friendUserId);
      _setError(null); // Reset error nếu thành công
    } catch (e) {
      _setError("Lỗi khi gửi yêu cầu kết bạn: $e");
    } finally {
      _setLoading(false);
    }
  }

  // Hủy yêu cầu kết bạn
  Future<void> cancelFriendRequest(
      String currentUserId, String friendUserId) async {
    if (currentUserId.isEmpty || friendUserId.isEmpty) {
      _setError("UID người dùng không hợp lệ.");
      return;
    }

    _setLoading(true);
    try {
      await _userService.cancelFriendRequest(currentUserId, friendUserId);
      _setError(null); // Reset error nếu thành công
    } catch (e) {
      _setError("Lỗi khi hủy yêu cầu kết bạn: $e");
    } finally {
      _setLoading(false);
    }
  }

  // Chấp nhận yêu cầu kết bạn
  Future<void> acceptFriendRequest(
      String currentUserId, String friendUserId) async {
    if (currentUserId.isEmpty || friendUserId.isEmpty) {
      _setError("UID người dùng không hợp lệ.");
      return;
    }

    _setLoading(true);
    try {
      await _userService.acceptFriendRequest(currentUserId, friendUserId);
      _setError(null); // Reset error nếu thành công
    } catch (e) {
      _setError("Lỗi khi chấp nhận yêu cầu kết bạn: $e");
    } finally {
      _setLoading(false);
    }
  }

  // Từ chối yêu cầu kết bạn
  Future<void> rejectFriendRequest(
      String currentUserId, String friendUserId) async {
    if (currentUserId.isEmpty || friendUserId.isEmpty) {
      _setError("UID người dùng không hợp lệ.");
      return;
    }

    _setLoading(true);
    try {
      await _userService.rejectFriendRequest(currentUserId, friendUserId);
      _setError(null); // Reset error nếu thành công
    } catch (e) {
      _setError("Lỗi khi từ chối yêu cầu kết bạn: $e");
    } finally {
      _setLoading(false);
    }
  }

  // Hủy kết bạn
  Future<void> unfriend(String currentUserId, String friendUserId) async {
    if (currentUserId.isEmpty || friendUserId.isEmpty) {
      _setError("UID người dùng không hợp lệ.");
      return;
    }

    _setLoading(true);
    try {
      await _userService.unfriend(currentUserId, friendUserId);
      _setError(null); // Reset error nếu thành công
    } catch (e) {
      _setError("Lỗi khi hủy kết bạn: $e");
    } finally {
      _setLoading(false);
    }
  }

  //tìm kiếm người dùng stream
  Stream<List<UserModel>> searchUsersStream(String query) {
    if (query.isEmpty) {
      return Stream.value([]); // Trả về Stream rỗng khi từ khóa rỗng
    }

    try {
      final stream = _userService.searchUsersStream(query);
      return stream;
    } catch (e) {
      debugPrint('Error searching users: $e');
      return Stream.value([]);
    }
  }
}
