# Báo Cáo Tiến Độ Dự Án VBGO

**Ngày giờ:** 16/05/2026
**Trạng thái:** Tạm nghỉ

## Các công việc đã hoàn thành trong phiên:
1. **Hoàn thiện kết nối Firebase Realtime Database**: Cập nhật file `firebase_service.dart` để đồng bộ xe, trạm, lịch sử chuyến đi, và giao tiếp điều khiển đóng/mở khóa xe cũng như trạng thái ngã xe với ESP32.
2. **Cập nhật UI Đăng nhập & Đăng ký**: Tích hợp luồng xác thực Firebase Auth. User mới đăng ký sẽ tự động được tặng 300,000 VND vào ví.
3. **Cập nhật UI Màn hình Chính (Home)**: Tải và hiển thị danh sách các xe thực tế từ Firebase, chia theo trạm.
4. **Cập nhật Bản đồ (Map)**: Hiển thị các trạm và marker vị trí xe. Hỗ trợ hiển thị vị trí thực của phần cứng ESP32.
5. **Cập nhật Chuyến đi (Active Trip)**: Tích hợp đồng hồ bấm giờ (timer) thật, tự động tính phí (5k/giờ) và cập nhật số dư ví trên Firebase khi trả xe.
6. **Màn hình Profile & History**: Hoàn thiện các luồng xem số dư ví, nạp tiền (giả lập), xem lịch sử di chuyển.
7. **Sửa lỗi Code & Dọn dẹp**: Fix các lỗi phân tích mã (analyze errors) liên quan đến định tuyến và truyền tham số `currentUser`.

## Các công việc đang dang dở / Cần làm tiếp:
- **Build file APK**: Lệnh `flutter build apk` đã được chạy thử nhưng chưa hoàn thiện do người dùng tạm nghỉ sớm. Khi quay lại, tiến hành chạy lại lệnh này nghiệm thu.
- **Kiểm tra ESP32 thực tế**: Nên test lại luồng quét QR và gửi lệnh mở khóa tới phần cứng ESP32.

Tất cả thay đổi code đã được lưu trữ an toàn. Bạn có thể build thử APK khi quay trở lại làm việc.
