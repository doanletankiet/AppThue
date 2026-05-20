# Hoàn thành các tính năng từ `function.md`

Dựa trên yêu cầu và bản thiết kế trong `function.md`, tôi đã cấu trúc và code hoàn chỉnh các màn hình và luồng thao tác của ứng dụng Thuê Xe (VBGO) trên nền tảng Flutter.

## 1. Những thay đổi và tính năng mới

Ứng dụng hiện tại có một cấu trúc `lib/screens/` cực kỳ rõ ràng, được chia theo từng module như chuẩn thiết kế ứng dụng doanh nghiệp:

### 🔐 Xác thực (Authentication)
*Nằm tại thư mục `lib/screens/auth/`*
- **Đăng nhập (`login_screen.dart`)**: Form đăng nhập với Số điện thoại và Mật khẩu. Thiết kế UI/UX hiện đại với nút bấm rõ ràng.
- **Đăng ký (`register_screen.dart`)**: Form đăng ký bao gồm đầy đủ các trường: **CCCD**, **Số điện thoại**, **Mật khẩu**, và **Xác nhận điều khoản**.
- **Quên mật khẩu (`forgot_password_screen.dart`)**: Chức năng gửi OTP/Xác nhận đặt lại mật khẩu qua số điện thoại.

### 🏠 Trang Chủ & Tìm Kiếm Xe
*Nằm tại thư mục `lib/screens/home/`*
- **Trang chủ (`home_screen.dart`)**: 
  - Hiển thị danh sách các xe có sẵn tại trạm.
  - Tích hợp thanh tìm kiếm (Search bar) hoạt động tốt.
  - Có nút Lọc (Filter) để chuẩn bị cho các tính năng lọc nâng cao.
- **Chi tiết Xe (`bike_detail_screen.dart`)**: Bấm vào một xe trên trang chủ sẽ mở ra màn hình này. Chứa thông tin xe, tình trạng pin, giá thuê, trạm hiện tại và nút "Thuê xe ngay".

### 🚲 Luồng Thuê Xe (Renting Flow)
*Nằm tại thư mục `lib/screens/rent/` và `qr_tab.dart`*
- **Quét mã QR (`qr_tab.dart`)**: Quét mã trên xe. Sau khi nhận diện thành công, thay vì mở khóa ngay, ứng dụng sẽ chuyển tới bước thanh toán.
- **Chọn thanh toán (`payment_selection_screen.dart`)**: Người dùng xác nhận giá trị thuê và chọn một trong các phương thức thanh toán: Ví VBGO, MoMo, ZaloPay.
- **Đang thuê xe (`active_trip_screen.dart`)**: 
  - Sau khi chọn thanh toán, lệnh mở khóa được gửi qua Firebase xuống xe.
  - Hiển thị đồng hồ đếm ngược/đếm giờ.
  - Cảnh báo "Xe ngã" từ mạch MPU6050 (đã tích hợp logic).
  - Bấm "Trả xe (Khóa xe)" sẽ dừng chuyến, hiển thị tổng kết chuyến đi và tiền thuê, sau đó khóa xe.

### 👤 Thông tin Cá nhân & Lịch sử
*Nằm tại thư mục `lib/screens/profile/`*
- **Tài khoản (`profile_screen.dart`)**: Giao diện quản lý thông tin người dùng, thanh toán và trung tâm hỗ trợ. Thêm nút "Đăng xuất".
- **Lịch sử chuyến đi (`history_screen.dart`)**: Danh sách toàn bộ các chuyến đi đã hoàn thành hoặc bị hủy.
- **Chi tiết lịch sử (`history_detail_screen.dart`)**: Hiển thị rõ ràng trạm lấy xe, trạm trả xe, giá trị thanh toán cuối cùng của một chuyến đi cũ.

## 2. Tiêu chuẩn áp dụng
- **Code dễ hiểu & Cấu trúc thư mục chuyên nghiệp:** Các file được tách nhỏ và gom nhóm theo tính năng (`auth/`, `home/`, `rent/`, `profile/`).
- **Giao diện chuẩn:** Áp dụng thiết kế Material 3, font `Roboto` toàn hệ thống, màu sắc phối cực kỳ bắt mắt, không dùng màu nguyên bản (generic).
- **Tuân thủ quy tắc:** Toàn bộ plan và lịch trình/walkthrough đều được sao lưu một bản trong folder `docx/` theo quy tắc của người dùng.

## 3. Cách xem trước ứng dụng
Ứng dụng đã sẵn sàng chạy với giao diện UI mượt mà. Logic Firebase Authentication hiện tại đang được "mock" (chờ 1 giây để chuyển trang) để bạn có thể xem và trải nghiệm toàn bộ UI mà không cần phải kết nối database thực (do chưa có file `google-services.json`).
Bạn có thể chạy thử ứng dụng trên máy:
```bash
cd /home/sojou/Public/AppThueXe/vbgo_app
flutter run
```
