/// Model cho Comment
class Comment {
  final int id;
  final String content;
  final DateTime createdAt;
  final int likeCount;
  final List<Comment> replies;
  bool isLiked; // Client-side state

  Comment({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.likeCount,
    required this.replies,
    this.isLiked = false,
  });

  /// Tạo Comment từ JSON response
  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      likeCount: json['likeCount'] ?? 0,
      replies:
          (json['replies'] as List?)
              ?.map((r) => Comment.fromJson(r))
              .toList() ??
          [],
    );
  }

  /// Chuyển Comment sang JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'likeCount': likeCount,
      'replies': replies.map((r) => r.toJson()).toList(),
    };
  }

  /// Tạo copy với các thuộc tính mới
  Comment copyWith({int? likeCount, bool? isLiked, List<Comment>? replies}) {
    return Comment(
      id: id,
      content: content,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      replies: replies ?? this.replies,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}
