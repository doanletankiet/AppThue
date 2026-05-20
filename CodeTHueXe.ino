#include <WiFi.h>
#include <FirebaseESP32.h>
#include <Wire.h>
#include <AccelStepper.h>
#include <TinyGPS++.h>
#include <HardwareSerial.h>

// --- THÔNG TIN CẤU HÌNH ---
#define WIFI_SSID "RUAXE_THAIBINH"
#define WIFI_PASSWORD "123456789"
#define FIREBASE_HOST "thuexedap-fb1fa-default-rtdb.asia-southeast1.firebasedatabase.app"
#define FIREBASE_AUTH "AIzaSyCgIdFXjjgRoym-zGAH3STrGZws1MnVTD8"
#define PHONE_NUMBER "+84395028702"

// --- KHAI BÁO CHÂN LINH KIỆN ---
#define STEP_PIN 26
#define DIR_PIN 27
#define BUZZER_PIN 13
#define RX_GPS 35
#define TX_GPS 32
#define RX_SIM 16
#define TX_SIM 17

// --- ĐỐI TƯỢNG ---
FirebaseData fbdb;
FirebaseAuth auth;
FirebaseConfig config;
TinyGPSPlus gps;
AccelStepper stepper(AccelStepper::DRIVER, STEP_PIN, DIR_PIN);
HardwareSerial SerialGPS(1); 
HardwareSerial SerialSIM(2);

// --- BIẾN TOÀN CỤC ---
unsigned long lastUpdate = 0;
unsigned long lastHealthCheck = 0;
const int updateInterval = 1500; 
const int healthInterval = 10000; // 10 giây check linh kiện 1 lần

String currentStatusKey = "";
String lastCondition = "";
bool isCalling = false;
bool hasCalled = false;
unsigned long callStartTime = 0;
double lockedLat = 0, lockedLng = 0;

// --- HÀM KIỂM TRA LINH KIỆN (HEALTH CHECK) ---
void checkSystemHealth() {
  Serial.println("\n========= KIỂM TRA LINH KIỆN =========");
  
  // 1. Kiểm tra MPU6050
  Wire.beginTransmission(0x68);
  byte error = Wire.endTransmission();
  if (error == 0) {
    Serial.println("[OK] Cảm biến MPU6050: Hoạt động");
    Firebase.setString(fbdb, "Health/MPU6050", "Hoạt động");
  } else {
    Serial.println("[LỖI] Cảm biến MPU6050: Mất kết nối (Kiểm tra dây I2C)");
    Firebase.setString(fbdb, "Health/MPU6050", "Lỗi");
  }

  // 2. Kiểm tra GPS
  if (gps.charsProcessed() < 10) {
    Serial.println("[LỖI] GPS: Không nhận được dữ liệu (Kiểm tra chân RX/TX)");
    Firebase.setString(fbdb, "Health/GPS", "Lỗi dây");
  } else {
    String gpsStatus = (gps.satellites.value() > 0) ? "Tốt" : "Chờ vệ tinh";
    Serial.print("[OK] GPS: "); Serial.println(gpsStatus);
    Firebase.setString(fbdb, "Health/GPS", gpsStatus);
  }

  // 3. Kiểm tra SIM
  SerialSIM.println("AT");
  delay(100);
  if (SerialSIM.available()) {
    String res = SerialSIM.readString();
    if (res.indexOf("OK") != -1) {
      Serial.println("[OK] Module SIM: Phản hồi tốt");
      Firebase.setString(fbdb, "Health/SIM", "Hoạt động");
    } else {
      Serial.println("[LỖI] Module SIM: Có phản hồi nhưng sai lệnh");
      Firebase.setString(fbdb, "Health/SIM", "Lỗi phản hồi");
    }
  } else {
    Serial.println("[LỖI] Module SIM: Không phản hồi (Kiểm tra nguồn/dây)");
    Firebase.setString(fbdb, "Health/SIM", "Mất kết nối");
  }
  Serial.println("======================================\n");
}

// --- HÀM XỬ LÝ KHÓA/MỞ ---
void handleLockLogic(String status) {
  if (status == "mở khóa") {
    Serial.println(">>> Đang mở khóa xe...");
    stepper.moveTo(1000); // Quay đến vị trí mở
    stepper.runToPosition();
    lockedLat = 0; lockedLng = 0; // Hủy vị trí chốt
  } 
  else if (status == "đóng khóa") {
    Serial.println(">>> Đang đóng khóa xe...");
    stepper.moveTo(0); // Quay về vị trí đóng
    stepper.runToPosition();
    if (gps.location.isValid()) {
      lockedLat = gps.location.lat();
      lockedLng = gps.location.lng();
      Serial.printf("Vị trí chốt: %f, %f\n", lockedLat, lockedLng);
    }
  }
}

void setup() {
  Serial.begin(115200);
  Wire.begin();
  
  pinMode(BUZZER_PIN, OUTPUT);
  digitalWrite(BUZZER_PIN, LOW);

  // Khởi tạo Motor
  stepper.setMaxSpeed(1000);
  stepper.setAcceleration(500);

  // Khởi tạo UART
  SerialGPS.begin(115200, SERIAL_8N1, RX_GPS, TX_GPS);
  SerialSIM.begin(115200, SERIAL_8N1, RX_SIM, TX_SIM);

  // Khởi tạo WiFi
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("Kết nối WiFi...");
  while (WiFi.status() != WL_CONNECTED) { delay(500); Serial.print("."); }
  Serial.println("\nWiFi OK!");

  // Khởi tạo Firebase
  config.host = FIREBASE_HOST;
  config.signer.tokens.legacy_token = FIREBASE_AUTH;
  Firebase.begin(&config, &auth);

  // Đánh thức MPU6050
  Wire.beginTransmission(0x68);
  Wire.write(0x6B); Wire.write(0x00);
  Wire.endTransmission();

  checkSystemHealth();
}

void loop() {
  // Đọc GPS liên tục
  while (SerialGPS.available() > 0) {
    gps.encode(SerialGPS.read());
  }

  if (millis() - lastUpdate >= updateInterval) {
    lastUpdate = millis();

    // 1. Đọc Firebase (Trạng thái khóa)
    if (Firebase.getString(fbdb, "/statuskey")) {
      String status = fbdb.stringData();
      if (status != currentStatusKey) {
        currentStatusKey = status;
        handleLockLogic(status);
      }
    }

    // 2. Kiểm tra xe ngã (MPU6050)
    Wire.beginTransmission(0x68);
    Wire.write(0x3B);
    Wire.endTransmission();
    Wire.requestFrom(0x68, 6);
    int16_t ax = Wire.read() << 8 | Wire.read();
    int16_t ay = Wire.read() << 8 | Wire.read();
    int16_t az = Wire.read() << 8 | Wire.read();

    float AccX = ax / 16384.0;
    float AccY = ay / 16384.0;
    float AccZ = az / 16384.0;
    float angleX = atan2(AccX, AccZ) * 180.0 / PI;
    float angleY = atan2(AccY, AccZ) * 180.0 / PI;

    String condition = (abs(angleX) > 45 || abs(angleY) > 45) ? "Xe ngã" : "Bình thường";
    
    if (condition != lastCondition) {
      Firebase.setString(fbdb, "/VehicleCondition", condition);
      Serial.print("Trạng thái xe: "); Serial.println(condition);
      lastCondition = condition;
      if (condition == "Bình thường") hasCalled = false; 
    }

    // 3. Logic báo động & Gọi điện
    if (currentStatusKey == "đóng khóa") {
      if (condition == "Xe ngã") {
        digitalWrite(BUZZER_PIN, HIGH);
        if (!hasCalled) {
          Serial.println("!!! CẢNH BÁO: Xe ngã. Đang gọi điện...");
          SerialSIM.println("ATD" + String(PHONE_NUMBER) + ";");
          callStartTime = millis();
          isCalling = true;
          hasCalled = true;
        }
      }
      
      // Kiểm tra dắt xe trộm (Geofence 15 mét)
      if (lockedLat != 0 && gps.location.isValid()) {
        double dist = TinyGPSPlus::distanceBetween(lockedLat, lockedLng, gps.location.lat(), gps.location.lng());
        if (dist > 15.0) {
          digitalWrite(BUZZER_PIN, HIGH);
          Serial.printf("!!! CẢNH BÁO: Xe bị dời vị trí %.2fm\n", dist);
        }
      }
    } else {
      digitalWrite(BUZZER_PIN, LOW);
    }

    // 4. Gửi GPS lên Firebase
    if (gps.location.isValid()) {
      Firebase.setFloat(fbdb, "Location/Lat", gps.location.lat());
      Firebase.setFloat(fbdb, "Location/Lng", gps.location.lng());
      Serial.printf("GPS: %.6f, %.6f | Sat: %d\n", gps.location.lat(), gps.location.lng(), gps.satellites.value());
    }

    // 5. Tự động cúp máy sau 10s
    if (isCalling && (millis() - callStartTime >= 10000)) {
      SerialSIM.println("ATH");
      isCalling = false;
      Serial.println(">>> Đã cúp máy.");
    }
  }

  // Check linh kiện định kỳ
  if (millis() - lastHealthCheck >= healthInterval) {
    checkSystemHealth();
    lastHealthCheck = millis();
  }
}
