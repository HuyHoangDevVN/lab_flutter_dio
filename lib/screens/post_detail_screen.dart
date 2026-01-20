import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/post.dart';
import '../models/comment.dart';
import '../services/api_service.dart';

/// Màn hình chi tiết bài viết với comments
class PostDetailScreen extends StatefulWidget {
  final int postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _commentController = TextEditingController();

  Post? _post;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPostDetail();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  /// Tải chi tiết post từ API
  Future<void> _loadPostDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final post = await _apiService.getPostById(widget.postId);
      setState(() {
        _post = post;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  /// Toggle like cho post
  Future<void> _togglePostLike() async {
    if (_post == null) return;

    try {
      final response = _post!.isLiked
          ? await _apiService.unlikePost(_post!.id)
          : await _apiService.likePost(_post!.id);

      setState(() {
        _post = _post!.copyWith(
          likeCount: response['likeCount'],
          isLiked: !_post!.isLiked,
        );
      });
    } catch (e) {
      _showError('Lỗi: ${e.toString()}');
    }
  }

  /// Thêm comment mới
  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;
    if (_post == null) return;

    try {
      final newComment = await _apiService.addComment(
        postId: _post!.id,
        content: _commentController.text.trim(),
      );

      setState(() {
        _post = _post!.copyWith(comments: [..._post!.comments, newComment]);
      });

      _commentController.clear();
      FocusScope.of(context).unfocus();

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã thêm comment')));
      }
    } catch (e) {
      _showError('Lỗi: ${e.toString()}');
    }
  }

  /// Xóa comment
  Future<void> _deleteComment(Comment comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa comment này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true && _post != null) {
      try {
        await _apiService.deleteComment(comment.id);
        setState(() {
          _post = _post!.copyWith(
            comments: _post!.comments.where((c) => c.id != comment.id).toList(),
          );
        });
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Đã xóa comment')));
        }
      } catch (e) {
        _showError('Lỗi: ${e.toString()}');
      }
    }
  }

  /// Toggle like comment
  Future<void> _toggleCommentLike(Comment comment) async {
    try {
      final response = comment.isLiked
          ? await _apiService.unlikeComment(comment.id)
          : await _apiService.likeComment(comment.id);

      setState(() {
        final comments = _post!.comments.map((c) {
          if (c.id == comment.id) {
            return c.copyWith(
              likeCount: response['likeCount'],
              isLiked: !c.isLiked,
            );
          }
          return c;
        }).toList();
        _post = _post!.copyWith(comments: comments);
      });
    } catch (e) {
      _showError('Lỗi: ${e.toString()}');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết bài viết'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPostDetail,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loadPostDetail,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (_post == null) {
      return const Center(child: Text('Không tìm thấy bài viết'));
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadPostDetail,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPostContent(),
                  const SizedBox(height: 24),
                  _buildCommentsSection(),
                ],
              ),
            ),
          ),
        ),
        _buildCommentInput(),
      ],
    );
  }

  Widget _buildPostContent() {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image
        if (_post!.imageUrl != null && _post!.imageUrl!.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              "https://lab-api.aiotlab.edu.vn${_post!.imageUrl!}",
              width: double.infinity,
              height: 400,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: double.infinity,
                  height: 300,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.broken_image, size: 64),
                );
              },
            ),
          ),
        const SizedBox(height: 16),
        // Title
        Text(
          _post!.title,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          dateFormat.format(_post!.createdAt),
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const Divider(height: 24),
        // Content
        Text(_post!.content, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 16),
        // Like button
        Row(
          children: [
            _LikeButton(
              isLiked: _post!.isLiked,
              likeCount: _post!.likeCount,
              onTap: _togglePostLike,
            ),
            const SizedBox(width: 16),
            Icon(Icons.comment_outlined, size: 20, color: Colors.grey.shade600),
            const SizedBox(width: 4),
            Text(
              '${_post!.comments.length} bình luận',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCommentsSection() {
    if (_post!.comments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(
                Icons.comment_outlined,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'Chưa có bình luận nào',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bình luận (${_post!.comments.length})',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ..._post!.comments.map(
          (comment) => _CommentCard(
            comment: comment,
            onLike: () => _toggleCommentLike(comment),
            onDelete: () => _deleteComment(comment),
          ),
        ),
      ],
    );
  }

  Widget _buildCommentInput() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            offset: const Offset(0, -2),
            blurRadius: 4,
          ),
        ],
      ),
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 8,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _commentController,
              decoration: InputDecoration(
                hintText: 'Viết bình luận...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _addComment(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: _addComment,
            icon: const Icon(Icons.send),
            tooltip: 'Gửi',
          ),
        ],
      ),
    );
  }
}

/// Widget hiển thị comment
class _CommentCard extends StatelessWidget {
  final Comment comment;
  final VoidCallback onLike;
  final VoidCallback onDelete;

  const _CommentCard({
    required this.comment,
    required this.onLike,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.blue.shade100,
                  child: Icon(
                    Icons.person,
                    size: 20,
                    color: Colors.blue.shade700,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    dateFormat.format(comment.createdAt),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18),
                  color: Colors.red.shade400,
                  onPressed: onDelete,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              comment.content,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            _LikeButton(
              isLiked: comment.isLiked,
              likeCount: comment.likeCount,
              onTap: onLike,
              small: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget nút Like với animation
class _LikeButton extends StatefulWidget {
  final bool isLiked;
  final int likeCount;
  final VoidCallback onTap;
  final bool small;

  const _LikeButton({
    required this.isLiked,
    required this.likeCount,
    required this.onTap,
    this.small = false,
  });

  @override
  State<_LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<_LikeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward().then((_) => _controller.reverse());
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.small ? 18.0 : 22.0;

    return InkWell(
      onTap: _handleTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _scaleAnimation,
              child: Icon(
                widget.isLiked ? Icons.favorite : Icons.favorite_border,
                color: widget.isLiked ? Colors.red : Colors.grey,
                size: size,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '${widget.likeCount}',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: widget.small ? 12 : 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
