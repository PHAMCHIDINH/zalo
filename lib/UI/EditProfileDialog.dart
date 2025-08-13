import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:zalo/Model/UserModel.dart';
import 'package:zalo/Service/CloudinaryService.dart';
import 'package:zalo/ViewModel/UserViewModel.dart';

class EditProfileDialog extends StatefulWidget {
  final UserModel user;
  final CloudinaryService cloudinaryService;

  const EditProfileDialog({
    super.key,
    required this.user,
    required this.cloudinaryService,
  });

  @override
  _EditProfileDialogState createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isUpdating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _phoneController = TextEditingController(text: widget.user.phone);
    _bioController = TextEditingController(text: widget.user.bio);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isUpdating = true;
      _error = null;
    });

    try {
      String? newAvatarUrl;
      if (_imageFile != null) {
        newAvatarUrl = await widget.cloudinaryService.uploadImage(_imageFile!);
      }

      final updatedUser = UserModel(
        uid: widget.user.uid,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        avatarUrl: newAvatarUrl ?? widget.user.avatarUrl,
        bio: _bioController.text.trim(),
      );

      await context.read<UserViewModel>().updateUser(updatedUser);
      Navigator.of(context).pop(); // Close the dialog on success
    } catch (e) {
      setState(() {
        _error = 'Cập nhật thất bại. Vui lòng thử lại.';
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
      title: const Text('Chỉnh sửa thông tin'),
      content: SingleChildScrollView(
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 40,
                backgroundImage: _imageFile != null
                    ? FileImage(_imageFile!)
                    : widget.user.avatarUrl.isNotEmpty
                        ? NetworkImage(widget.user.avatarUrl)
                        : const AssetImage('assets/images/user.png')
                            as ImageProvider,
              ),
            ),
            const SizedBox(height: 10),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Tên người dùng
                  TextFormField(
                    controller: _nameController,
                    decoration:
                        const InputDecoration(labelText: 'Tên người dùng'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Tên không được để trống';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  // Số điện thoại
                  TextFormField(
                    controller: _phoneController,
                    decoration:
                        const InputDecoration(labelText: 'Số điện thoại'),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Số điện thoại không được để trống';
                      }
                      // Add more validation if needed
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  // Tiểu sử
                  TextFormField(
                    controller: _bioController,
                    decoration: const InputDecoration(labelText: 'Tiểu sử'),
                    maxLines: 3,
                  ),
                ],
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
          onPressed: _isUpdating ? null : _updateProfile,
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
