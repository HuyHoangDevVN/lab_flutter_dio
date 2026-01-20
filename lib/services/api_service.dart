import 'dart:io';
import 'package:dio/dio.dart';
import '../models/post.dart';
import '../models/comment.dart';

/// Service quản lý tất cả API calls sử dụng Dio
class ApiService {
  static const String baseUrl = "https://lab-api.aiotlab.edu.vn";
  static const String apiVersion = "v1";

  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Thêm interceptor để log
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        logPrint: (obj) => print(obj),
      ),
    );
  }

  // ==================== POST APIS ====================

  /// Lấy tất cả posts
  Future<List<Post>> getPosts() async {
    try {
      final response = await _dio.get('/api/$apiVersion/posts');
      final List<dynamic> data = response.data;
      return data.map((json) => Post.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Lấy chi tiết 1 post theo ID
  Future<Post> getPostById(int id) async {
    try {
      final response = await _dio.get('/api/$apiVersion/posts/$id');
      return Post.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Tạo post mới với ảnh
  Future<Post> createPost({
    required String title,
    required String content,
    File? imageFile,
  }) async {
    try {
      final formData = FormData.fromMap({'Title': title, 'Content': content});

      if (imageFile != null) {
        formData.files.add(
          MapEntry(
            'Image',
            await MultipartFile.fromFile(
              imageFile.path,
              filename: imageFile.path.split('/').last,
            ),
          ),
        );
      }

      final response = await _dio.post(
        '/api/$apiVersion/posts',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return Post.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Xóa post
  Future<void> deletePost(int id) async {
    try {
      await _dio.delete('/api/$apiVersion/posts/$id');
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Like post
  Future<Map<String, dynamic>> likePost(int postId) async {
    try {
      final response = await _dio.post('/api/$apiVersion/posts/$postId/like');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Unlike post
  Future<Map<String, dynamic>> unlikePost(int postId) async {
    try {
      final response = await _dio.delete('/api/$apiVersion/posts/$postId/like');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== COMMENT APIS ====================

  /// Thêm comment vào post
  Future<Comment> addComment({
    required int postId,
    required String content,
  }) async {
    try {
      final response = await _dio.post(
        '/api/$apiVersion/posts/$postId/comments',
        data: {'content': content},
      );
      return Comment.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Xóa comment
  Future<void> deleteComment(int commentId) async {
    try {
      await _dio.delete('/api/$apiVersion/comments/$commentId');
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Like comment
  Future<Map<String, dynamic>> likeComment(int commentId) async {
    try {
      final response = await _dio.post(
        '/api/$apiVersion/comments/$commentId/like',
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Unlike comment
  Future<Map<String, dynamic>> unlikeComment(int commentId) async {
    try {
      final response = await _dio.delete(
        '/api/$apiVersion/comments/$commentId/like',
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== ERROR HANDLING ====================

  /// Xử lý lỗi từ Dio và trả về message thân thiện
  String _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Kết nối timeout. Vui lòng thử lại.';
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          if (statusCode == 404) {
            return 'Không tìm thấy dữ liệu.';
          } else if (statusCode == 500) {
            return 'Lỗi server. Vui lòng thử lại sau.';
          }
          return 'Lỗi: ${error.response?.statusMessage ?? "Unknown"}';
        case DioExceptionType.cancel:
          return 'Yêu cầu đã bị hủy.';
        case DioExceptionType.unknown:
          return 'Lỗi kết nối. Kiểm tra mạng của bạn.';
        default:
          return 'Đã xảy ra lỗi không xác định.';
      }
    }
    return error.toString();
  }
}
