import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zalo/Model/PostModel.dart';
import 'package:zalo/Service/CloudinaryService.dart';
import 'package:provider/provider.dart';
import 'package:zalo/ViewModel/PostViewModel.dart';
import 'package:video_player/video_player.dart';

class EditPostDialog extends StatefulWidget {
  final PostModel post;

  const EditPostDialog({super.key, required this.post});

  @override
  _EditPostDialogState createState() => _EditPostDialogState();
}

class _EditPostDialogState extends State<EditPostDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _contentController;
  File? _selectedMediaFile;
  bool _isVideo = false;
  VideoPlayerController? _videoController;
  final ImagePicker _picker = ImagePicker();
  final CloudinaryService _cloudinaryService = CloudinaryService();
  bool _isUpdating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController(text: widget.post.content);

    // Nếu bài viết có video, khởi tạo VideoPlayerController
    if (widget.post.videoUrl != null && widget.post.videoUrl!.isNotEmpty) {
      _isVideo = true;
      _videoController = VideoPlayerController.network(widget.post.videoUrl!)
        ..initialize().then((_) {
          setState(() {});
        });
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    _videoController?.dispose(); // Giải phóng VideoPlayerController
    super.dispose();
  }

  // Hàm chọn ảnh hoặc video
  Future<void> _pickMedia() async {
    final media = await showDialog<XFile?>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Chọn phương tiện'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.image),
                  title: const Text('Chọn ảnh'),
                  onTap: () async {
                    final pickedFile =
                        await _picker.pickImage(source: ImageSource.gallery);
                    Navigator.pop(context, pickedFile);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.videocam),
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
        });

    if (media != null) {
      if (media.path.endsWith('.mp4')) {
        _isVideo = true;
        _selectedMediaFile = File(media.path);

        // Khởi tạo VideoPlayerController cho video mới
        _videoController?.dispose();
        _videoController = VideoPlayerController.file(_selectedMediaFile!)
          ..initialize().then((_) {
            setState(() {});
          });
      } else {
        _isVideo = false;
        _selectedMediaFile = File(media.path);

        // Hủy VideoPlayerController nếu đang phát video
        _videoController?.dispose();
        _videoController = null;
      }

      setState(() {});
    }
  }

  // Hàm xóa phương tiện đã chọn
  void _clearMedia() {
    setState(() {
      _selectedMediaFile = null;
      _isVideo = false;
      _videoController?.dispose();
      _videoController = null;
    });
  }

  // Cập nhật bài viết
  Future<void> _updatePost() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isUpdating = true;
      _error = null;
    });

    try {
      String? newImageUrl = widget.post.imageUrl;
      String? newVideoUrl = widget.post.videoUrl;

      // Nếu có phương tiện mới, tải lên Cloudinary
      if (_selectedMediaFile != null) {
        if (_isVideo) {
          newVideoUrl =
              await _cloudinaryService.uploadVideo(_selectedMediaFile!);
          newImageUrl = null; // Xóa ảnh nếu thay bằng video
        } else {
          newImageUrl =
              await _cloudinaryService.uploadImage(_selectedMediaFile!);
          newVideoUrl = null; // Xóa video nếu thay bằng ảnh
        }
      }

      // Tạo đối tượng PostModel mới với thông tin cập nhật
      final updatedPost = PostModel(
        id: widget.post.id,
        userId: widget.post.userId,
        userName: widget.post.userName,
        userAvatar: widget.post.userAvatar,
        content: _contentController.text.trim(),
        imageUrl: newImageUrl,
        videoUrl: newVideoUrl,
        likes: widget.post.likes,
        likedUserIds: widget.post.likedUserIds,
        comments: widget.post.comments,
        commentsList: widget.post.commentsList,
        createdAt: widget.post.createdAt,
      );

      await context.read<PostViewModel>().updatePost(updatedPost);
      Navigator.of(context).pop(); // Đóng dialog sau khi cập nhật thành công
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bài viết đã được cập nhật')),
      );
    } catch (e) {
      setState(() {
        _error = 'Cập nhật bài viết thất bại. Vui lòng thử lại.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Chỉnh sửa bài viết'),
      content: SingleChildScrollView(
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickMedia,
              child: Stack(
                children: [
                  _selectedMediaFile != null
                      ? _isVideo
                          ? _videoController != null &&
                                  _videoController!.value.isInitialized
                              ? AspectRatio(
                                  aspectRatio:
                                      _videoController!.value.aspectRatio,
                                  child: VideoPlayer(_videoController!),
                                )
                              : const Center(child: CircularProgressIndicator())
                          : Image.file(
                              _selectedMediaFile!,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                      : widget.post.videoUrl != null &&
                              widget.post.videoUrl!.isNotEmpty
                          ? AspectRatio(
                              aspectRatio:
                                  _videoController?.value.aspectRatio ?? 16 / 9,
                              child: VideoPlayer(_videoController!),
                            )
                          : widget.post.imageUrl != null &&
                                  widget.post.imageUrl!.isNotEmpty
                              ? Image.network(
                                  widget.post.imageUrl!,
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                )
                              : const Icon(
                                  Icons.camera_alt,
                                  size: 100,
                                  color: Colors.grey,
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
            ),
            const SizedBox(height: 10),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _contentController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Nội dung',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nội dung không được để trống';
                  }
                  return null;
                },
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isUpdating ? null : () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: _isUpdating ? null : _updatePost,
          child: _isUpdating
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Cập nhật'),
        ),
      ],
    );
  }
}
