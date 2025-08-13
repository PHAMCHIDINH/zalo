import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:zalo/View/HomePage.dart';
import 'package:zalo/ViewModel/PostViewModel.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  _CreatePostScreenState createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _contentController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? _selectedFile;
  bool _isVideo = false;
  VideoPlayerController? _videoController;
  bool _isLoading = false; // Trạng thái đang tải

  // Hàm chọn ảnh hoặc video
  Future<void> _pickMedia() async {
    final media = await showDialog<XFile?>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Chọn ảnh hoặc video',
            style: TextStyle(color: Colors.blue),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.image, color: Colors.blue),
                title: const Text('Chọn ảnh'),
                onTap: () async {
                  final pickedFile =
                      await _picker.pickImage(source: ImageSource.gallery);
                  Navigator.pop(context, pickedFile);
                },
              ),
              ListTile(
                leading: const Icon(Icons.videocam, color: Colors.blue),
                title: const Text('Chọn video'),
                onTap: () async {
                  final pickedFile =
                      await _picker.pickVideo(source: ImageSource.gallery);
                  Navigator.pop(context, pickedFile);
                },
              ),
            ],
          ),
        );
      },
    );

    if (media != null) {
      if (media.path.endsWith('.mp4')) {
        _isVideo = true;
        _selectedFile = File(media.path);

        // Khởi tạo VideoPlayerController cho video
        _videoController = VideoPlayerController.file(_selectedFile!)
          ..initialize().then((_) {
            setState(() {});
          });
      } else {
        _isVideo = false;
        _selectedFile = File(media.path);

        // Hủy controller nếu đã có
        _videoController?.dispose();
        _videoController = null;
      }

      setState(() {});
    }
  }

  // Xóa ảnh hoặc video đã chọn
  void _clearMedia() {
    setState(() {
      _selectedFile = null;
      _isVideo = false;
      _videoController?.dispose();
      _videoController = null;
    });
  }

  @override
  void dispose() {
    _contentController.dispose();
    _videoController?.dispose(); // Giải phóng VideoPlayerController
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo bài viết'),
        backgroundColor: Colors.blue[300],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nhập nội dung bài viết
                Card(
                  elevation: 3,
                  shadowColor: Colors.blue.shade100,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: _contentController,
                      decoration: const InputDecoration(
                        hintText: 'Bạn đang nghĩ gì?',
                        border: InputBorder.none,
                      ),
                      maxLines: 5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Hiển thị ảnh/video đã chọn
                if (_selectedFile != null)
                  Stack(
                    children: [
                      Card(
                        elevation: 3,
                        shadowColor: Colors.blue[300],
                        margin: const EdgeInsets.all(8.0),
                        child: _isVideo
                            ? (_videoController != null &&
                                    _videoController!.value.isInitialized)
                                ? AspectRatio(
                                    aspectRatio:
                                        _videoController!.value.aspectRatio,
                                    child: VideoPlayer(_videoController!),
                                  )
                                : const Center(
                                    child: CircularProgressIndicator(),
                                  )
                            : Image.file(
                                _selectedFile!,
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: GestureDetector(
                          onTap: _clearMedia,
                          child: const CircleAvatar(
                            backgroundColor: Colors.black54,
                            child: Icon(Icons.close, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
                // Nút chọn ảnh/video
                ElevatedButton.icon(
                  onPressed: _pickMedia,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[300],
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.add_photo_alternate,
                      color: Colors.white),
                  label: const Text(
                    'Chọn ảnh hoặc video',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(height: 16),
                // Nút đăng bài
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: () async {
                          if (_contentController.text.trim().isEmpty &&
                              _selectedFile == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Vui lòng nhập nội dung hoặc chọn ảnh/video')),
                            );
                            return;
                          }

                          setState(() {
                            _isLoading = true;
                          });

                          final postViewModel = context.read<PostViewModel>();
                          await postViewModel.createPost(
                            _contentController.text,
                            imageFile: _isVideo ? null : _selectedFile,
                            videoFile: _isVideo ? _selectedFile : null,
                          );

                          setState(() {
                            _isLoading = false;
                          });

                          if (postViewModel.errorMessage == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Đăng bài thành công!')),
                            );
                            _contentController.clear();
                            _clearMedia();
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const HomePage()),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(postViewModel.errorMessage!)),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[300],
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text(
                          'Đăng bài',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
