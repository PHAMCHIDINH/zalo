import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = 'du6uhi2fb'; // Tên Cloudinary của bạn
  static const String uploadPreset = 'chidinh'; // Upload preset đã tạo

  /// Hàm upload ảnh lên Cloudinary
  Future<String?> uploadImage(File imageFile) async {
    const url = 'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

    try {
      // Tạo request HTTP
      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.fields['upload_preset'] = uploadPreset;

      // Tạo ID duy nhất cho ảnh
      final uniqueId = DateTime.now().millisecondsSinceEpoch.toString();
      request.fields['public_id'] = 'image_$uniqueId';

      // Thêm ảnh vào request
      request.files
          .add(await http.MultipartFile.fromPath('file', imageFile.path));

      // Gửi yêu cầu và nhận phản hồi
      final response = await request.send();

      if (response.statusCode == 200) {
        // Xử lý phản hồi thành công
        final responseBody = await response.stream.bytesToString();
        final jsonResponse = json.decode(responseBody);

        // Trả về URL ảnh
        return jsonResponse['secure_url'];
      } else {
        // In lỗi chi tiết nếu upload thất bại
        debugPrint(
            'Failed to upload image to Cloudinary: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      // Xử lý exception
      debugPrint('Error uploading image to Cloudinary: $e');
      return null;
    }
  }

  /// Hàm xóa ảnh trên Cloudinary
  Future<void> deleteImage(String imageUrl) async {
    const url = 'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

    try {
      // Tạo request HTTP
      final request = http.Request('DELETE', Uri.parse(url));
      request.headers['Content-Type'] = 'application/json';

      // Tạo body cho request
      final body = json.encode({
        'public_id': imageUrl,
        'upload_preset': uploadPreset,
      });
      request.body = body;

      // Gửi yêu cầu và nhận phản hồi
      final response = await request.send();

      if (response.statusCode == 200) {
        // Xử lý phản hồi thành công
        debugPrint('Image deleted successfully.');
      } else {
        // In lỗi chi tiết nếu xóa thất bại
        debugPrint(
            'Failed to delete image from Cloudinary: ${response.statusCode}');
      }
    } catch (e) {
      // Xử lý exception
      debugPrint('Error deleting image from Cloudinary: $e');
    }
  }

  /// Hàm upload video lên Cloudinary
  Future<String?> uploadVideo(File videoFile) async {
    const url = 'https://api.cloudinary.com/v1_1/$cloudName/video/upload';

    try {
      // Tạo request HTTP
      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.fields['upload_preset'] = uploadPreset;

      // Tạo ID duy nhất cho video
      final uniqueId = DateTime.now().millisecondsSinceEpoch.toString();
      request.fields['public_id'] = 'video_$uniqueId';

      // Thêm video vào request
      request.files
          .add(await http.MultipartFile.fromPath('file', videoFile.path));

      // Gửi yêu cầu và nhận phản hồi
      final response = await request.send();

      if (response.statusCode == 200) {
        // Xử lý phản hồi thành công
        final responseBody = await response.stream.bytesToString();
        final jsonResponse = json.decode(responseBody);

        // Trả về URL video
        return jsonResponse['secure_url'];
      } else {
        // In lỗi chi tiết nếu upload thất bại
        debugPrint(
            'Failed to upload video to Cloudinary: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      // Xử lý exception
      debugPrint('Error uploading video to Cloudinary: $e');
      return null;
    }
  }

  /// Hàm xóa video trên Cloudinary
  Future<void> deleteVideo(String videoUrl) async {
    const url = 'https://api.cloudinary.com/v1_1/$cloudName/video/upload';

    try {
      // Tạo request HTTP
      final request = http.Request('DELETE', Uri.parse(url));
      request.headers['Content-Type'] = 'application/json';

      // Tạo body cho request
      final body = json.encode({
        'public_id': videoUrl,
        'upload_preset': uploadPreset,
      });
      request.body = body;

      // Gửi yêu cầu và nhận phản hồi
      final response = await request.send();

      if (response.statusCode == 200) {
        // Xử lý phản hồi thành công
        debugPrint('Video deleted successfully.');
      } else {
        // In lỗi chi tiết nếu xóa thất bại
        debugPrint(
            'Failed to delete video from Cloudinary: ${response.statusCode}');
      }
    } catch (e) {
      // Xử lý exception
      debugPrint('Error deleting video from Cloudinary: $e');
    }
  }
}
