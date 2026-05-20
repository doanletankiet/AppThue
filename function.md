Chức năng
1. thông tin người dùng
 + Thêm thông tin cá nhận
 + Thêm phương thức thanh toán Zalo
 + Đổi mật khẩu

2. trang login
+ Chưa có đăng kí, đăng nhập, hãy thêm và lưu ở firebase ( realtime database ) mục user

3. Thông tin xe 
+ Tạo data ở firebase ( realtime database ) tạo ra trạm, có xe đạp, (Tạo ra 2 trạm để test) link với data esp32 đã gửi lên,
+ Map phải hiện đúng vị trí xe đạp từ firebase
+ Có nút thuê xe (Mở khóa) tính theo giờ (5k / 1h), khi trả xe (khóa xe)
4. Sẵn tạo dự liệu ảo trên firebase để nhiều xe từng trạm
- Mỗi trạm sẽ có các xe đạp,trạng thái xe, vị trí xe trên bản đồ
- Tạo thêm ví tiền để nạp từ zalo pay ( để 300k để test thuê xe)
-Xe đạp sẽ có trạng thái "sẵn sàng", "đang thuê", "hỏng", tương ứng vị trí trên firebase
*Data firebase có mẫu ở file data.json