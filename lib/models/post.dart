import 'comment.dart';

/// Model cho Post
class Post {
  final int id;
  final String title;
  final String content;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int likeCount;
  final List<Comment> comments;
  bool isLiked; // Client-side state để track like status

  Post({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.createdAt,
    this.updatedAt,
    required this.likeCount,
    required this.comments,
    this.isLiked = false,
  });

  /// Tạo Post từ JSON response của API
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      imageUrl: json['imageUrl'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      likeCount: json['likeCount'] ?? 0,
      comments:
          (json['comments'] as List?)
              ?.map((c) => Comment.fromJson(c))
              .toList() ??
          [],
    );
  }

  /// Chuyển Post sang JSON để gửi lên API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'likeCount': likeCount,
      'comments': comments.map((c) => c.toJson()).toList(),
    };
  }

  /// Tạo copy của Post với các thuộc tính mới
  Post copyWith({int? likeCount, bool? isLiked, List<Comment>? comments}) {
    return Post(
      id: id,
      title: title,
      content: content,
      imageUrl: imageUrl,
      createdAt: createdAt,
      updatedAt: updatedAt,
      likeCount: likeCount ?? this.likeCount,
      comments: comments ?? this.comments,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}
