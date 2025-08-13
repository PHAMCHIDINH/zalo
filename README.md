# Zalo Clone

Ứng dụng Zalo Clone được xây dựng bằng Flutter, hỗ trợ đa nền tảng (Android, iOS, Web, Desktop). Dự án này mô phỏng các tính năng cơ bản của ứng dụng Zalo như đăng nhập, chat, đăng bài, quản lý bạn bè...

## Tính năng chính

- Đăng nhập/Đăng ký tài khoản
- Chat cá nhân, nhóm
- Đăng bài, bình luận, like
- Quản lý bạn bè, gửi lời mời kết bạn
- Chỉnh sửa thông tin cá nhân
- Hỗ trợ đa nền tảng: Android, iOS, Web, Windows, macOS, Linux

## Công nghệ sử dụng

- Flutter
- Firebase (Auth, Firestore, Storage)
- Provider (quản lý trạng thái)
- Cloudinary (lưu trữ hình ảnh)

## Cài đặt & chạy dự án

1. Cài đặt Flutter SDK: [Flutter Setup](https://flutter.dev/docs/get-started/install)
2. Clone dự án:
	```bash
	git clone https://github.com/PHAMCHIDINH/zalo.git
	cd zalo
	```
3. Cài đặt các package:
	```bash
	flutter pub get
	```
4. Chạy ứng dụng trên thiết bị hoặc emulator:
	```bash
	flutter run
	```
	- Để chạy trên thiết bị ảo Android, hãy mở Android Emulator trước.

## Cấu trúc thư mục

- `lib/Model/`: Định nghĩa các model dữ liệu
- `lib/Service/`: Các service xử lý logic, kết nối Firebase
- `lib/View/`: Các màn hình giao diện
- `lib/ViewModel/`: Quản lý trạng thái, logic cho View
- `assets/`: Tài nguyên hình ảnh
- `test/`: Unit test

## Đóng góp

Mọi đóng góp đều được hoan nghênh! Vui lòng tạo pull request hoặc issue nếu bạn muốn đóng góp hoặc báo lỗi.

## License

MIT License.
