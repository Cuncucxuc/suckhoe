# SứcKhỏe+ — Ứng dụng Theo dõi & Quản lý Sức khỏe Cá nhân & Gia đình tích hợp AI

**SứcKhỏe+** là ứng dụng di động và web đa nền tảng được xây dựng bằng **Flutter**, **Firebase** và **Google Gemini AI**, hỗ trợ người dùng theo dõi toàn diện chỉ số sức khỏe hằng ngày, dinh dưỡng, nước uống, luyện tập, thời tiết theo vị trí GPS thực tế và kết nối quản lý sức khỏe giữa phụ huynh và con cái.

---

## Tính năng nổi bật

### 1. Xác thực & Hồ sơ sức khỏe cá nhân
* **Đăng ký / Đăng nhập / Khôi phục mật khẩu** qua **Firebase Authentication** và **Cloud Firestore** (kiểm tra email tồn tại trên hệ thống, hỗ trợ đặt lại mật khẩu trực tiếp).
* **Hồ sơ sức khỏe cá nhân**: lưu trữ chiều cao, cân nặng, ngày sinh, giới tính, nhóm máu, liên hệ khẩn cấp; tự động tính chỉ số **BMI**, phân loại tình trạng cơ thể và lượng nước khuyến nghị mỗi ngày (`35 ml/kg`).

### 2. Theo dõi chỉ số sức khỏe & Hoạt động hằng ngày
* **Chỉ số cơ thể (`HealthRecords`)**: ghi nhận và theo dõi lịch sử cân nặng, huyết áp tâm thu/tâm trương (kèm cảnh báo ngưỡng bất thường), nhịp tim, đường huyết, thân nhiệt, SpO2.
* **Theo dõi nước uống (`WaterIntake`)**: ghi nhận nhanh theo cốc (`+250ml`), thiết lập mục tiêu ngày và lịch nhắc uống nước định kỳ bằng thông báo cục bộ.
* **Dinh dưỡng & Gợi ý món ăn (`Nutrition`)**:
  * Kho **50+ món ăn Việt Nam** tìm kiếm có dấu & không dấu (gõ `cơm`, `phở`, `bún`, `gà`...).
  * Nhập khối lượng (gram) hoặc chọn khẩu phần chuẩn để **tự động tính Calories, Đạm (Protein), Tinh bột (Carbs), Chất béo (Fat)**.
  * Hỗ trợ chụp/chọn ảnh món ăn để **Gemini Vision AI** nhận diện món và ước tính dinh dưỡng.
* **Luyện tập có hướng dẫn (`Guided Workouts`)**:
  * **10 bài tập theo lộ trình** (*Khởi động sáng, Thư giãn cổ vai gáy, Cardio nhẹ, Toàn thân tại nhà, HIIT 6 phút, Săn chắc bụng & Core, Săn chắc mông & đùi, Yoga trước khi ngủ, Tập tay vai ngực không tạ, Nhảy dây & Bật sức bền*).
  * Đồng hồ đếm ngược từng động tác, thời gian nghỉ, tự tính thời gian thực tế & calo tiêu hao lưu vào nhật ký.
* **Biểu đồ mức tiêu thụ trong tuần (T2 → CN)**:
  * Tổng hợp trực quan **Calo nạp**, **Nước uống (ml)** và **Vận động (kcal & phút tập)** theo từng ngày trong tuần bằng `fl_chart`.
  * Hỗ trợ chuyển tuần trước/tuần sau và chạm từng cột ngày để xem chi tiết cả 3 chỉ số.

### 3. Quản lý Gia đình (Phụ huynh & Con cái)
* **Tạo & Tham gia nhóm bằng mã mời 6 ký tự** (VD: `GD0001`): phụ huynh tạo nhóm nhận mã, đổi mã mời mới hoặc quản lý thành viên; con cái nhập mã để tham gia.
* **Phụ huynh theo dõi con từ xa**: xem chiều cao/cân nặng/BMI, tổng quan hôm nay và biểu đồ mức tiêu thụ tuần (T2 → CN) của từng thành viên.
* **Nhắc uống nước / uống thuốc Realtime**:
  * Phụ huynh gửi lời nhắc trực tiếp từ màn hình chi tiết con.
  * Máy con nhận thông báo đẩy cục bộ + thẻ nhắc nổi bật ngay đầu **Trang chủ**, bấm xác nhận 1 chạm (`+250ml` hoặc `Đã xong`) và đồng bộ trạng thái hoàn thành ngược lại cho phụ huynh.

### 4. Trợ lý AI Sức khỏe & Thời tiết GPS thực tế
* **Bong bóng AI nổi (kéo thả tự do)**: xuất hiện trên mọi màn hình chính, chạm để mở màn hình **AI hỏi đáp sức khỏe** tích hợp **Google Gemini (`gemini-2.5-flash`)**, lưu lịch sử hội thoại trên Firestore và hỗ trợ xóa lịch sử.
* **Thời tiết theo GPS thực tế**: sử dụng `geolocator` lấy tọa độ GPS thiết bị, dịch ngược địa danh tiếng Việt và hiển thị nhiệt độ, độ ẩm, chỉ số UV từ **Open-Meteo** (không cần API key).

---

## Kiến trúc & Công nghệ sử dụng

* **Framework**: Flutter (Dart SDK `^3.11.1`) — hỗ trợ **Android** và **Web**.
* **Kiến trúc**: **MVVM + Repository Pattern** (`View` ↔ `ViewModel` (`Provider` + `ChangeNotifier`) ↔ `Repository` ↔ `Service` ↔ `Firebase / REST API`).
* **Điều hướng**: `go_router` với cơ chế tự động chuyển hướng theo trạng thái đăng nhập.
* **Backend & Cloud**:
  * `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`.
* **Trí tuệ nhân tạo**: `google_generative_ai` (Gemini Chat & Vision).
* **Tiện ích & Biểu đồ**: `fl_chart`, `geolocator`, `flutter_local_notifications`, `image_picker`, `shared_preferences`, `http`, `intl`, `uuid`.

---

## Cấu trúc thư mục

```text
lib/
├── main.dart                     # Khởi tạo Firebase, Notification, MultiProvider & GoRouter
├── firebase_options.dart         # Cấu hình FlutterFire cho Android / iOS / Web
├── core/
│   ├── base/                     # BaseViewModel quản lý loading, error, dispose an toàn
│   ├── constants/                # AppColors, AppTextStyles, VietnameseFoods (50+ món ăn)
│   ├── router/                   # Cấu hình định tuyến GoRouter
│   ├── theme/                    # Material 3 Theme (AppTheme)
│   ├── utils/                    # HealthCalculator (BMI, BMR, nước), Validators
│   └── widgets/                  # Các widget dùng chung
├── data/
│   ├── repositories/             # AuthRepository, HealthRepository, FamilyRepository, ChatRepository, WeatherRepository
│   └── services/                 # AuthService, FirestoreService, FamilyService, GeminiService, WeatherService, NotificationService
├── models/                       # UserModel, HealthProfileModel, HealthRecordModel, MealModel, WaterIntakeModel, ExerciseModel, GuidedWorkout, FamilyModel, FamilyReminderModel, ReminderModel, ChatMessageModel, WeatherModel
├── viewmodels/                   # AuthViewModel, HealthProfileViewModel, HealthRecordViewModel, WaterIntakeViewModel, ExerciseViewModel, MealViewModel, WeeklyStatsViewModel, FamilyViewModel, ReminderViewModel, ChatViewModel, WeatherViewModel
└── views/
    ├── auth/                     # Splash, Đăng nhập, Đăng ký, Quên mật khẩu
    ├── main/                     # MainScreen (5 tab trượt mượt + bong bóng AI nổi)
    ├── home/                     # Trang chủ, thẻ thời tiết GPS, nhắc nhở từ phụ huynh, tổng quan
    ├── health_profile/           # Hồ sơ sức khỏe cá nhân & chỉnh sửa
    ├── health_records/           # Danh sách & ghi nhận chỉ số sức khỏe
    ├── activity/                 # Tổng quan hoạt động & biểu đồ tuần WeeklyConsumptionCard
    ├── water/                    # Theo dõi & nhắc nhở uống nước
    ├── nutrition/                # Dinh dưỡng, gợi ý món ăn theo gram & phân tích ảnh AI
    ├── exercise/                 # Danh sách 10 bài tập hướng dẫn & màn hình tập đếm giờ
    ├── family/                   # Quản lý nhóm gia đình, mã mời 6 ký tự, chi tiết & nhắc nhở con
    ├── chat/                     # Màn hình AI hỏi đáp sức khỏe & FloatingAiBubble
    ├── reminders/                # Lịch nhắc nhở cá nhân
    └── profile/                  # Tài khoản cá nhân & đăng xuất
```

---

## Cấu trúc dữ liệu Cloud Firestore

| Collection | Mô tả |
| :--- | :--- |
| `users` | Thông tin tài khoản người dùng (`uid`, `fullName`, `email`, `createdAt`, `updatedAt`) |
| `healthProfiles` | Hồ sơ sức khỏe cá nhân (`height`, `weight`, `dateOfBirth`, `gender`, `bloodType`, ...) |
| `healthRecords` | Lịch sử chỉ số đo lường (cân nặng, huyết áp, nhịp tim, đường huyết, thân nhiệt, SpO2) |
| `meals` | Nhật ký bữa ăn (`name`, `mealType`, `calories`, `protein`, `carbs`, `fat`, `eatenAt`) |
| `waterIntake` | Nhật ký uống nước (`amountMl`, `drinkType`, `loggedAt`) |
| `exercises` | Nhật ký luyện tập (`name`, `category`, `durationMinutes`, `caloriesBurned`, `exercisedAt`) |
| `families` | Nhóm gia đình (`name`, `inviteCode`, `ownerId`, `memberIds`, `members`) |
| `familyReminders` | Lời nhắc phụ huynh gửi con (`fromUid`, `fromName`, `toUid`, `type`, `message`, `isDone`) |
| `reminders` | Lịch nhắc nhở cá nhân |
| `chatMessages` | Lịch sử trò chuyện với AI Trợ lý Sức khỏe |

---

## Hướng dẫn cài đặt & Chạy dự án

### 1. Yêu cầu môi trường
* Flutter SDK `>= 3.11.1`
* Android Studio / Android SDK (JDK 17) để build Android APK
* Tài khoản Firebase (đã bật **Authentication Email/Password** và **Cloud Firestore**)
* Gemini API Key từ [Google AI Studio](https://aistudio.google.com/apikey)

### 2. Cài đặt thư viện
```bash
flutter pub get
```

### 3. Cấu hình API & Firebase
* Cấu hình Firebase bằng `flutterfire configure` (hoặc đặt `android/app/google-services.json` và `lib/firebase_options.dart`).
* Điền Gemini API Key vào `apiKey` trong `lib/data/services/gemini_service.dart`.

### 4. Chạy ứng dụng
```bash
# Chạy trên thiết bị Android / máy ảo
flutter run

# Build và chạy trên Web
flutter build web
```

### 5. Xuất file Android APK (Release)
```bash
flutter build apk --release
```
File APK xuất ra tại: `build/app/outputs/flutter-apk/app-release.apk`.

---

## Kiểm thử tự động (Testing)

Dự án bao gồm bộ kiểm thử đơn vị (Unit Test) và kiểm thử giao diện (Widget Test) cho bộ tính toán y tế, Validators, Models, ViewModels, thống kê tuần và quản lý gia đình:

```bash
# Kiểm tra tĩnh toàn dự án
flutter analyze

# Chạy toàn bộ test (24 test cases)
flutter test
```
