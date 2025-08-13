import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zalo/Model/UserModel.dart';
import 'package:zalo/View/ListChatScreen.dart';
import 'package:zalo/ViewModel/ChatViewModel.dart';
import 'package:zalo/ViewModel/UserViewModel.dart';

class FriendRequestScreen extends StatefulWidget {
  @override
  _FriendRequestScreenState createState() => _FriendRequestScreenState();
}

class _FriendRequestScreenState extends State<FriendRequestScreen> {
  final UserViewModel _userViewModel = UserViewModel();
  final ChatViewModel _chatViewModel = ChatViewModel();
  final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';

  void _setLoading(bool value) {
    setState(() {
      _isLoading = value;
    });
  }

  void _setError(String? message) {
    setState(() {
      _error = message;
    });
  }

  // Hàm chung để xử lý các hành động kết bạn
  Future<void> _handleFriendRequest(
    String friendUserId,
    Future<void> Function(String, String) action,
    String actionMessage,
  ) async {
    _setLoading(true);
    try {
      await action(currentUserId, friendUserId);
      _setError(null);
    } catch (e) {
      _setError("$actionMessage: $e");
    } finally {
      _setLoading(false);
    }
  }

  // Hàm lọc người dùng để loại bỏ người dùng hiện tại
  Future<List<UserModel>> _loadFilteredUsers() async {
    List<UserModel> users = await _userViewModel.loadAllUsers();
    return users.where((user) => user.uid != currentUserId).toList();
  }

  // Hàm hiển thị các hành động cho từng trạng thái bạn bè
  Widget _buildTrailingButtons(UserModel user, bool isFriend,
      bool isRequestSent, bool isRequestReceived) {
    if (isFriend) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.remove_circle_outline),
            onPressed: () => _handleFriendRequest(
                user.uid, _userViewModel.unfriend, "Lỗi khi hủy kết bạn"),
          ),
          IconButton(
            icon: Icon(Icons.chat),
            onPressed: () {
              _chatViewModel.createChat(currentUserId, user.uid);
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => ListChatScreen()));
            },
          ),
        ],
      );
    } else if (isRequestReceived) {
      return IconButton(
        icon: Icon(Icons.cancel),
        onPressed: () => _handleFriendRequest(user.uid,
            _userViewModel.cancelFriendRequest, "Lỗi khi hủy yêu cầu kết bạn"),
      );
    } else if (isRequestSent) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.check),
            onPressed: () => _handleFriendRequest(
                user.uid,
                _userViewModel.acceptFriendRequest,
                "Lỗi khi chấp nhận yêu cầu kết bạn"),
          ),
          IconButton(
            icon: Icon(Icons.clear),
            onPressed: () => _handleFriendRequest(
                user.uid,
                _userViewModel.rejectFriendRequest,
                "Lỗi khi từ chối yêu cầu kết bạn"),
          ),
        ],
      );
    } else {
      return IconButton(
        icon: Icon(Icons.person_add),
        onPressed: () => _handleFriendRequest(user.uid,
            _userViewModel.sendFriendRequest, "Lỗi khi gửi yêu cầu kết bạn"),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Quản lý bạn bè"),
        actions: [
          // Thanh tìm kiếm
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: UserSearchDelegate(
                  searchUsersStream: _userViewModel.searchUsersStream,
                  currentUserId: currentUserId,
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      _error!,
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                Expanded(
                  child: StreamBuilder<List<UserModel>>(
                    stream: _searchQuery.isEmpty
                        ? Stream.fromFuture(_userViewModel
                            .loadAllUsers()) // Trả về tất cả người dùng khi không có tìm kiếm
                        : _userViewModel.searchUsersStream(
                            _searchQuery), // Trả về người dùng theo từ khóa tìm kiếm
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Đã xảy ra lỗi'));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Center(child: Text('Không có người dùng nào'));
                      } else {
                        List<UserModel> users = snapshot.data!;
                        return ListView.builder(
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            final user = users[index];
                            bool isFriend =
                                user.friends.contains(currentUserId);
                            bool isRequestSent =
                                user.friendRequestsSent.contains(currentUserId);
                            bool isRequestReceived = user.friendRequestsReceived
                                .contains(currentUserId);

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundImage: NetworkImage(user.avatarUrl),
                              ),
                              title: Text(user.name),
                              subtitle: Text(isFriend
                                  ? 'Đã là bạn'
                                  : isRequestReceived
                                      ? 'Yêu cầu đã gửi'
                                      : isRequestSent
                                          ? 'Yêu cầu kết bạn nhận'
                                          : 'Chưa kết bạn'),
                              trailing: _buildTrailingButtons(user, isFriend,
                                  isRequestSent, isRequestReceived),
                            );
                          },
                        );
                      }
                    },
                  ),
                )
              ],
            ),
    );
  }
}

class UserSearchDelegate extends SearchDelegate {
  final Function(String) searchUsersStream;
  final String currentUserId;

  UserSearchDelegate(
      {required this.searchUsersStream, required this.currentUserId});

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
          showSuggestions(context);
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return StreamBuilder<List<UserModel>>(
      stream: searchUsersStream(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Đã xảy ra lỗi'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('Không tìm thấy kết quả'));
        } else {
          List<UserModel> users = snapshot.data!;
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              bool isFriend = user.friends.contains(currentUserId);
              bool isRequestSent =
                  user.friendRequestsSent.contains(currentUserId);
              bool isRequestReceived =
                  user.friendRequestsReceived.contains(currentUserId);

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(user.avatarUrl),
                ),
                title: Text(user.name),
                subtitle: Text(isFriend
                    ? 'Đã là bạn'
                    : isRequestReceived
                        ? 'Yêu cầu đã gửi'
                        : isRequestSent
                            ? 'Yêu cầu kết bạn nhận'
                            : 'Chưa kết bạn'),
                trailing: _buildTrailingButtons(
                    user, isFriend, isRequestSent, isRequestReceived),
              );
            },
          );
        }
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Container(); // You can customize suggestions as needed
  }

  // Hàm này dùng chung cho trailing actions của ListTile
  Widget _buildTrailingButtons(UserModel user, bool isFriend,
      bool isRequestSent, bool isRequestReceived) {
    if (isFriend) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.remove_circle_outline),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.chat),
            onPressed: () {},
          ),
        ],
      );
    } else if (isRequestReceived) {
      return IconButton(
        icon: Icon(Icons.cancel),
        onPressed: () {},
      );
    } else if (isRequestSent) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.check),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.clear),
            onPressed: () {},
          ),
        ],
      );
    } else {
      return IconButton(
        icon: Icon(Icons.person_add),
        onPressed: () {},
      );
    }
  }
}
