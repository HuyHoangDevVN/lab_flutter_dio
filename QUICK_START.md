# 🚀 QUICK START GUIDE

## ⚡ Chạy Nhanh (3 bước)

```bash
# 1. Cài dependencies
flutter pub get

# 2. Chạy app
flutter run

# 3. Tận hưởng! 🎉
```

---

## 📱 Demo Flow

### Bước 1: Xem danh sách posts

- Mở app → Tự động load posts từ API
- Pull down để refresh
- Tap vào post để xem chi tiết

### Bước 2: Tạo post mới

- Tap vào FAB (nút + ở góc)
- Nhập title và content
- Tap "Tạo"

### Bước 3: Like post

- Tap vào icon ❤️
- Xem animation nhẹ nhàng
- Like count tăng

### Bước 4: Thêm comment

- Tap vào post để xem chi tiết
- Nhập comment ở bottom
- Tap icon gửi

### Bước 5: Xóa post/comment

- Tap icon xóa (🗑️)
- Confirm xóa
- Done!

---

## 🎯 Test Checklist

- [ ] Load danh sách posts thành công
- [ ] Tạo post mới
- [ ] Like/Unlike post
- [ ] Xem chi tiết post
- [ ] Thêm comment
- [ ] Like/Unlike comment
- [ ] Xóa post
- [ ] Xóa comment
- [ ] Pull to refresh hoạt động
- [ ] Dark mode tự động theo hệ thống

---

## 🔍 Debug Tips

### 1. Không load được data?

**Kiểm tra:**

- Internet connection
- API base URL: `https://lab-api.aiotlab.edu.vn`
- Xem log trong console

**Log sẽ hiện:**

```
[DIO] REQUEST: GET /api/v1/posts
[DIO] RESPONSE: 200 OK
```

### 2. Lỗi compile?

```bash
# Clean và rebuild
flutter clean
flutter pub get
flutter run
```

### 3. Hot reload không hoạt động?

- Nhấn `R` trong terminal (Hot Reload)
- Nhấn `Shift + R` (Hot Restart)
- Hoặc click icon ⚡ trong IDE

---

## 📦 Cấu Trúc Code Đơn Giản

```
lib/
├── models/          ← Data classes (Post, Comment)
├── services/        ← API calls (Dio)
├── screens/         ← UI screens
└── main.dart        ← App entry point
```

**Muốn thêm feature mới?**

1. Thêm method trong `api_service.dart`
2. Tạo UI trong `screens/`
3. Gọi API và `setState()`
4. Done! 🎉

---

## 🎨 Customize Theme

**Thay đổi màu chủ đạo:**

Mở `lib/main.dart`, tìm và sửa:

```dart
colorScheme: ColorScheme.fromSeed(
  seedColor: Colors.blue,  // ← Đổi màu này!
  brightness: Brightness.light,
),
```

**Màu gợi ý:**

- `Colors.purple` - Tím
- `Colors.green` - Xanh lá
- `Colors.orange` - Cam
- `Colors.pink` - Hồng
- `Colors.teal` - Xanh ngọc

**Hot reload để xem ngay!**

---

## 🐛 Common Errors & Solutions

### Error: "DioException: Connection timeout"

**Nguyên nhân:** Không kết nối được API

**Giải pháp:**

1. Kiểm tra internet
2. Verify API URL
3. Tăng timeout trong `api_service.dart`:
   ```dart
   connectTimeout: const Duration(seconds: 60),
   ```

### Error: "type 'Null' is not a subtype of type 'String'"

**Nguyên nhân:** API trả về null cho field bắt buộc

**Giải pháp:**

1. Check model có nullable đúng không (`String?`)
2. Thêm null check: `?? 'default value'`

### Error: "setState() called after dispose()"

**Nguyên nhân:** Widget đã bị dispose khi API response

**Giải pháp:**

```dart
if (mounted) {
  setState(() { ... });
}
```

---

## 💡 Pro Tips

### 1. Xem HTTP requests

Mở Dio interceptor logs trong console:

```
[DIO] REQUEST: POST /api/v1/posts
[DIO] DATA: {"title":"Test","content":"Hello"}
[DIO] RESPONSE: 201 Created
```

### 2. Test nhanh API

Dùng tools:

- Postman
- Thunder Client (VS Code extension)
- curl command

### 3. Format code tự động

```bash
flutter format lib/
```

### 4. Analyze code

```bash
flutter analyze
```

---

## 📚 Đọc Thêm

**Trong project này:**

- `README_APP.md` - Overview & features
- `EXPLANATION.md` - Chi tiết code từng dòng
- `DIO.md` - API documentation

**External:**

- [Flutter Cookbook](https://flutter.dev/docs/cookbook)
- [Dio Package](https://pub.dev/packages/dio)
- [Material Design 3](https://m3.material.io/)

---

## 🎓 Next Steps

**Sau khi chạy thành công:**

1. Đọc `EXPLANATION.md` để hiểu code
2. Thử modify UI (màu sắc, fonts)
3. Thêm feature mới (search, filter)
4. Refactor code (extract widgets)

**Bài tập nâng cao:**

- [ ] Thêm pagination cho posts list
- [ ] Implement search posts
- [ ] Cache data offline (shared_preferences)
- [ ] Upload image cho posts
- [ ] Nested replies cho comments

---

## 🤝 Cần Giúp?

**Gặp lỗi?**

1. Đọc error message carefully
2. Check console logs
3. Google error message
4. Hỏi ChatGPT/GitHub Copilot

**Code không chạy?**

1. `flutter clean`
2. `flutter pub get`
3. Restart IDE
4. Restart device/emulator

---

**Happy Coding! 🚀✨**
