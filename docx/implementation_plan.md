# Kế Hoạch Triển Khai - Cập nhật theo `function.md` mới

## Tóm tắt yêu cầu
Dựa trên `function.md` đã được cập nhật, cần thực hiện các cải tiến sâu sau:

1. **Đăng nhập/Đăng ký thật** — kết nối Firebase Auth + lưu thông tin vào `/users`
2. **Thông tin người dùng** — Thêm thông tin cá nhân, phương thức ZaloPay, đổi mật khẩu
3. **Dữ liệu xe và trạm** — Cấu trúc dữ liệu `/stations` + `/bikes` trên Firebase với 2 trạm test
4. **Bản đồ thực** — Map hiển thị vị trí xe từ Firebase (GPS ESP32)
5. **Thuê xe tính giờ** — Logic tính 5k/giờ, cập nhật trạng thái xe trên Firebase
6. **Ví tiền** — Thêm ví 300k, nạp qua ZaloPay (mock UI)

---

## Cấu trúc Firebase đề xuất

```json
{
  "stations": {
    "station_01": {
      "name": "Trạm Đại học Quốc gia",
      "address": "Khu phố 6, Linh Trung, Thủ Đức",
      "lat": 10.8700,
      "lng": 106.8030
    },
    "station_02": {
      "name": "Trạm KTX Khu A",
      "address": "Linh Trung, Thủ Đức",
      "lat": 10.8750,
      "lng": 106.8000
    }
  },
  "bikes": {
    "BIKE_01": {
      "name": "Xe đạp điện E-Bike 01",
      "stationId": "station_01",
      "status": "sẵn sàng",
      "pricePerHour": 5000,
      "lat": 10.8700, "lng": 106.8030,
      "currentUserId": null
    }
  },
  "users": {
    "UID": {
      "name": "...", "phone": "...", "cccd": "...",
      "balance": 300000,
      "paymentMethods": { "zalopay": true }
    }
  },
  "trips": { "tripId": { "userId": "...", "bikeId": "...", "startTime": ..., "cost": ... } },
  "statuskey": "đóng khóa",
  "VehicleCondition": "Bình thường",
  "Location": { "Lat": 0, "Lng": 0 }
}
```

---

## Các thay đổi sẽ thực hiện

### 1. Models (`lib/models/`)
#### [NEW] `user_model.dart` — Model người dùng với `balance`, `cccd`, `paymentMethods`
#### [NEW] `bike_model.dart` — Model xe đạp với `status` (sẵn sàng/đang thuê/hỏng), `lat`, `lng`
#### [NEW] `station_model.dart` — Model trạm xe
#### [NEW] `trip_model.dart` — Model chuyến đi

### 2. Services (`lib/services/`)
#### [MODIFY] `firebase_service.dart` — Thêm các hàm: đọc danh sách xe theo trạm, cập nhật trạng thái, tính chi phí
#### [NEW] `auth_service.dart` — Đăng nhập/Đăng ký thật với Firebase Auth + lưu vào `/users`

### 3. Luồng Xác Thực
#### [MODIFY] `login_screen.dart` — Kết nối `auth_service.dart` thật
#### [MODIFY] `register_screen.dart` — Lưu thông tin vào Firebase, set ví 300k mặc định

### 4. Màn hình Chính
#### [MODIFY] `home_screen.dart` — Đọc danh sách xe từ Firebase thật, hiện trạng thái màu sắc
#### [MODIFY] `bike_detail_screen.dart` — Tích hợp nút Thuê Xe ghi vào Firebase

### 5. Map Tab
#### [MODIFY] `map_tab.dart` — Hiển thị đúng vị trí xe từ Firebase, pins các trạm

### 6. Luồng Thuê Xe
#### [MODIFY] `active_trip_screen.dart` — Tích hợp đồng hồ thật, tính tiền 5k/giờ, trừ ví

### 7. Thông tin Cá nhân
#### [MODIFY] `profile_screen.dart` — Hiển thị số dư ví, thêm ZaloPay, đổi mật khẩu

### 8. Script tạo dữ liệu ảo
#### [NEW] `firebase_seed_data.json` — File JSON dữ liệu mẫu 2 trạm + nhiều xe

---

## Kế hoạch kiểm tra
1. Đăng ký tài khoản mới → kiểm tra dữ liệu xuất hiện trong Firebase `/users`
2. Đăng nhập → vào Home → thấy danh sách xe từ `/bikes`
3. Bấm Thuê xe → `/bikes/BIKE_01/status` đổi thành `"đang thuê"` + `/statuskey` = `"mở khóa"`
4. Bấm Trả xe → tính tiền 5k/h trừ ví + `/bikes/BIKE_01/status` = `"sẵn sàng"`
5. Map hiện đúng vị trí GPS từ `/Location` và `/bikes`
