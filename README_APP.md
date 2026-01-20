# Flutter Dio Lab - Ứng dụng Mạng Xã Hội Đơn Giản

Ứng dụng Flutter demo sử dụng **Dio** để làm việc với REST API, thực hiện CRUD cho Posts và Comments.

## 🎯 Tính Năng

### Bài viết (Posts)

- ✅ Hiển thị danh sách bài viết
- ✅ Xem chi tiết bài viết
- ✅ Tạo bài viết mới
- ✅ Xóa bài viết
- ✅ Like/Unlike bài viết với animation

### Bình luận (Comments)

- ✅ Hiển thị comments theo bài viết
- ✅ Thêm comment mới
- ✅ Xóa comment
- ✅ Like/Unlike comment

### UI/UX

- ✅ Material Design 3
- ✅ Dark mode support
- ✅ Pull-to-refresh
- ✅ Animation nhẹ nhàng cho like button
- ✅ Loading và empty states
- ✅ Responsive design

## 🏗️ Cấu Trúc Dự Án

```
lib/
├── models/
│   ├── post.dart           # Model Post với fromJson/toJson
│   └── comment.dart        # Model Comment với fromJson/toJson
├── services/
│   └── api_service.dart    # API service sử dụng Dio
├── screens/
│   ├── post_list_screen.dart    # Màn hình danh sách posts
│   └── post_detail_screen.dart  # Màn hình chi tiết post & comments
└── main.dart               # Entry point với Material 3 theme
```

## 🚀 Cài Đặt và Chạy

### 1. Cài đặt dependencies

```bash
flutter pub get
```

### 2. Chạy ứng dụng

```bash
# Android
flutter run

# iOS
flutter run

# Web
flutter run -d chrome
```

## 📦 Dependencies

- **dio** (^5.4.0) - HTTP client cho API calls
- **intl** (^0.19.0) - Format date/time

## 🔧 Kiến Trúc Kỹ Thuật

### State Management

- Sử dụng **StatefulWidget** với **setState()**
- Đơn giản, dễ hiểu, phù hợp cho ứng dụng nhỏ

### API Integration

- Base URL: `https://lab-api.aiotlab.edu.vn`
- Sử dụng **Dio** với:
  - Timeout configuration
  - Error handling
  - Request/Response interceptors (logging)

### Models

```dart
// Post model
class Post {
  final int id;
  final String title;
  final String content;
  final int likeCount;
  final List<Comment> comments;
  bool isLiked; // Client-side state

  factory Post.fromJson(Map<String, dynamic> json) {...}
  Map<String, dynamic> toJson() {...}
}

// Comment model
class Comment {
  final int id;
  final String content;
  final int likeCount;
  bool isLiked; // Client-side state

  factory Comment.fromJson(Map<String, dynamic> json) {...}
  Map<String, dynamic> toJson() {...}
}
```

## 🎨 UI Components

### PostListScreen

- Card-based layout
- Pull-to-refresh
- FAB để tạo post mới
- Animated like button
- Loading indicator

### PostDetailScreen

- Chi tiết post
- List comments
- Input field để thêm comment
- Like buttons cho post và comments

### Animations

- Scale animation cho like button (1.0 → 1.3)
- Smooth transitions giữa screens
- Loading states

## 📱 Screenshots & Workflow

### Flow Chính

1. **Màn hình chính** → Danh sách posts
2. **Tap vào post** → Chi tiết post + comments
3. **FAB** → Tạo post mới
4. **Like button** → Toggle like với animation
5. **Comment input** → Thêm comment mới
6. **Pull down** → Refresh data

## 🛠️ API Endpoints

### Posts

- `GET /api/v1/posts` - Lấy tất cả posts
- `GET /api/v1/posts/{id}` - Lấy chi tiết post
- `POST /api/v1/posts` - Tạo post mới
- `DELETE /api/v1/posts/{id}` - Xóa post
- `POST /api/v1/posts/{id}/like` - Like post
- `DELETE /api/v1/posts/{id}/like` - Unlike post

### Comments

- `POST /api/v1/posts/{postId}/comments` - Thêm comment
- `DELETE /api/v1/comments/{id}` - Xóa comment
- `POST /api/v1/comments/{id}/like` - Like comment
- `DELETE /api/v1/comments/{id}/like` - Unlike comment

## 💡 Best Practices

1. **Error Handling**: Mọi API call đều có try-catch với message thân thiện
2. **Loading States**: Hiển thị loading indicator khi fetch data
3. **Empty States**: Hiển thị message khi không có data
4. **User Feedback**: SnackBar cho mọi action (success/error)
5. **Confirmation**: Dialog xác nhận trước khi xóa
6. **Refresh**: Pull-to-refresh để cập nhật data

## 🎓 Code Highlights

### 1. Dio Setup với Interceptors

```dart
ApiService() {
  _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));

  _dio.interceptors.add(LogInterceptor(...));
}
```

### 2. Like Animation

```dart
AnimationController _controller;
Animation<double> _scaleAnimation;

void _handleLike() {
  _controller.forward().then((_) => _controller.reverse());
  widget.onLike();
}
```

### 3. State Update sau API Call

```dart
final response = await _apiService.likePost(post.id);
setState(() {
  _post = _post.copyWith(
    likeCount: response['likeCount'],
    isLiked: true,
  );
});
```

## 🚦 Lưu Ý

- ⚠️ API không yêu cầu authentication trong lab này
- ⚠️ Like state được quản lý ở client (không persist trên server)
- ⚠️ Không có pagination (load toàn bộ posts)

## 📝 TODO (Mở Rộng)

- [ ] Thêm authentication
- [ ] Pagination cho posts list
- [ ] Upload ảnh cho posts
- [ ] Reply comments (nested comments)
- [ ] Search posts
- [ ] User profiles
- [ ] Dark mode toggle trong app

## 🤝 Hỗ Trợ

Nếu gặp lỗi kết nối API:

1. Kiểm tra internet connection
2. Xem log trong console (Dio interceptor)
3. Verify API base URL

## 📄 License

MIT License - Dự án giáo dục

---

**Developed with ❤️ using Flutter & Dio**
