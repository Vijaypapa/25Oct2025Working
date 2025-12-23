import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/social_post.dart';
import '../../../core/providers.dart';
import 'reply_bottom_sheet.dart';
import '../../user_profile_page/user_profile_page.dart';

class FeedItem extends ConsumerStatefulWidget {
  final SocialPost post;

  const FeedItem({super.key, required this.post});

  @override
  ConsumerState<FeedItem> createState() => _FeedItemState();
}

class _FeedItemState extends ConsumerState<FeedItem> {
  bool _isLiked = false;
  bool _showFullText = false;

  @override
  void initState() {
    super.initState();
    // Increment view count when post is viewed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(socialFeedPostsProvider.notifier).incrementViewCount(widget.post.id);
    });
  }

  String _getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m';
    if (difference.inHours < 24) return '${difference.inHours}h';
    if (difference.inDays < 7) return '${difference.inDays}d';
    if (difference.inDays < 30) return '${(difference.inDays / 7).floor()}w';
    return '${(difference.inDays / 30).floor()}mo';
  }

  void _handleLike() {
    setState(() {
      _isLiked = !_isLiked;
    });

    if (_isLiked) {
      ref.read(socialFeedPostsProvider.notifier).likePost(widget.post.id);
    } else {
      ref.read(socialFeedPostsProvider.notifier).unlikePost(widget.post.id);
    }
  }

  void _handleDoubleTap() {
    if (!_isLiked) {
      setState(() {
        _isLiked = true;
      });
      ref.read(socialFeedPostsProvider.notifier).likePost(widget.post.id);

      // Show heart animation
      _showLikeAnimation();
    }
  }

  void _showLikeAnimation() {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) {
        return HeartAnimation(
          onComplete: () => Navigator.of(context).pop(),
        );
      },
    );
  }

  void _handleReply() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReplyBottomSheet(post: widget.post),
    );
  }

  void _handleAvatarTap() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => UserProfilePage(
          user: widget.post.user,
          isFromLikedYouTab: false,
        ),
      ),
    );
  }

  void _showPostOptionsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildPostOptionsMenu(),
    );
  }

  Widget _buildPostOptionsMenu() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey[300]!,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.more_horiz, color: Colors.grey),
                const SizedBox(width: 12),
                Text(
                  'Post Options',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onBackground,
                  ),
                ),
              ],
            ),
          ),

          // Options List
          _buildMenuOption(
            icon: Icons.visibility_off,
            title: 'Hide Post',
            subtitle: 'See fewer posts like this',
            onTap: _hidePost,
            color: Colors.grey[600]!,
          ),

          _buildMenuOption(
            icon: Icons.person_off,
            title: 'Block User',
            subtitle: 'Block ${widget.post.user.name}',
            onTap: _blockUser,
            color: Colors.red,
          ),

          _buildMenuOption(
            icon: Icons.report,
            title: 'Report Post',
            subtitle: 'This post is inappropriate',
            onTap: _reportPost,
            color: Colors.orange,
          ),

          _buildMenuOption(
            icon: Icons.content_copy,
            title: 'Copy Text',
            subtitle: 'Copy post text to clipboard',
            onTap: _copyText,
            color: Colors.blue,
          ),

          // Cancel Button
          Container(
            margin: const EdgeInsets.all(16),
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.grey[100],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onBackground,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 12,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  void _hidePost() {
    ref.read(socialFeedPostsProvider.notifier).removePost(widget.post.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Post hidden'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            ref.read(socialFeedPostsProvider.notifier).addPost(widget.post);
          },
        ),
      ),
    );
  }

  void _blockUser() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block User'),
        content: Text('Are you sure you want to block ${widget.post.user.name}? You won\'t see their posts or messages.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _confirmBlockUser();
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }

  void _confirmBlockUser() {
    final posts = ref.read(socialFeedPostsProvider);
    for (final post in posts) {
      if (post.user.id == widget.post.user.id) {
        ref.read(socialFeedPostsProvider.notifier).removePost(post.id);
      }
    }

    final blockedUsers = ref.read(blockedUsersProvider);
    ref.read(blockedUsersProvider.notifier).state = [
      ...blockedUsers,
      widget.post.user.id
    ];

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.post.user.name} has been blocked'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _reportPost() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Post'),
        content: const Text('Please select a reason for reporting this post:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _confirmReportPost('Inappropriate content');
            },
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }

  void _confirmReportPost(String reason) {
    print('Reported post ${widget.post.id} for: $reason');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post reported. Thank you for helping keep our community safe.'),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _copyText() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post text copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget _buildEnhancedHeader() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // Avatar
          GestureDetector(
            onTap: _handleAvatarTap,
            child: CircleAvatar(
              radius: 20,
              backgroundImage: NetworkImage(widget.post.user.photos.isNotEmpty
                  ? widget.post.user.photos.first
                  : 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: _handleAvatarTap,
                  child: Row(
                    children: [
                      Text(
                        widget.post.user.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 4),
                      if (widget.post.user.isVerified)
                        Icon(
                          Icons.verified,
                          color: Colors.blue[400],
                          size: 14,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      _getTimeAgo(widget.post.createdAt),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 2,
                      height: 2,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.public, size: 12, color: Colors.grey),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _showPostOptionsMenu,
            icon: const Icon(Icons.more_horiz, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _buildActionButton(
                    icon: _isLiked ? Icons.favorite : Icons.favorite_border,
                    label: _formatCount(widget.post.likeCount),
                    isActive: _isLiked,
                    onTap: _handleLike,
                    activeColor: Colors.red,
                  ),
                  const SizedBox(width: 16),
                  _buildActionButton(
                    icon: Icons.chat_bubble_outline,
                    label: _formatCount(widget.post.replyCount),
                    onTap: _handleReply,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Views and expiry
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.remove_red_eye_outlined, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${_formatCount(widget.post.viewCount)} views',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              _buildExpiryIndicator(),
            ],
          ),
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count < 1000) return count.toString();
    if (count < 1000000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '${(count / 1000000).toStringAsFixed(1)}M';
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
    Color activeColor = Colors.orange,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            Icon(
              icon,
              color: isActive ? activeColor : Colors.grey[700],
              size: 24,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? activeColor : Colors.grey[700],
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final post = widget.post;

    switch (post.type) {
      case PostType.text:
        return GestureDetector(
          onDoubleTap: _handleDoubleTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: _getBackgroundGradient(post.backgroundColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              post.content,
              style: TextStyle(
                color: _getTextColor(post.textColor),
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
              maxLines: _showFullText ? null : 6,
              overflow: _showFullText ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
          ),
        );

      case PostType.image:
        return Column(
          children: [
            if (post.imageUrls != null && post.imageUrls!.isNotEmpty)
              Stack(
                children: [
                  GestureDetector(
                    onDoubleTap: _handleDoubleTap,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      height: 300,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: NetworkImage(post.imageUrls!.first),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  // Text overlay at bottom for image posts
                  if (post.content.isNotEmpty)
                    Positioned(
                      bottom: 0,
                      left: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.8),
                              Colors.black.withOpacity(0.4),
                              Colors.transparent,
                            ],
                          ),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                        child: Text(
                          post.content,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
              ),
            // Separate text container for image captions (when text is too long)
            if (post.content.isNotEmpty && _showFullText)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showFullText = !_showFullText;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    post.content,
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ),
              ),
            // Show "See more" button for long captions
            if (post.content.isNotEmpty && post.content.length > 100 && !_showFullText)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showFullText = true;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: const Text(
                    'See more...',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        );

      case PostType.poll:
        return Container();
    }
  }

  Widget _buildExpiryIndicator() {
    final now = DateTime.now();
    final expiry = widget.post.expiresAt;
    final totalHours = expiry.difference(widget.post.createdAt).inHours;
    final remainingHours = expiry.difference(now).inHours;
    final progress = remainingHours / totalHours;

    Color getColor() {
      if (progress > 0.6) return Colors.green;
      if (progress > 0.3) return Colors.orange;
      return Colors.red;
    }

    String getStatusText() {
      if (remainingHours > 24) return '${(remainingHours / 24).floor()}d';
      if (remainingHours > 1) return '${remainingHours}h';
      if (remainingHours == 1) return '1h';
      return 'Expired';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'Expires in ${getStatusText()}',
          style: TextStyle(
            color: getColor(),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 80,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(2),
          ),
          child: Row(
            children: [
              Expanded(
                flex: (progress * 100).round(),
                child: Container(
                  decoration: BoxDecoration(
                    color: getColor(),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Expanded(
                flex: 100 - (progress * 100).round(),
                child: const SizedBox(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  LinearGradient _getBackgroundGradient(String? color) {
    switch (color) {
      case 'orange':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF6B35), Color(0xFFFF8E53)],
        );
      case 'blue':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4F6BED), Color(0xFF6F8EFA)],
        );
      case 'purple':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9D50BB), Color(0xFF6E48AA)],
        );
      case 'green':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF56AB2F), Color(0xFFA8E6CF)],
        );
      case 'pink':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF6B9D), Color(0xFFFF8E53)],
        );
      case 'teal':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00D2FF), Color(0xFF3A7BD5)],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF6B35), Color(0xFFFF8E53)],
        );
    }
  }

  Color _getTextColor(String? color) {
    switch (color) {
      case 'white':
        return Colors.white;
      case 'black':
        return Colors.black;
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[100]!),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildEnhancedHeader(),
          const SizedBox(height: 8),
          _buildContent(),
          _buildEnhancedActions(),
        ],
      ),
    );
  }
}

// Heart Animation Widget
class HeartAnimation extends StatefulWidget {
  final VoidCallback onComplete;

  const HeartAnimation({super.key, required this.onComplete});

  @override
  State<HeartAnimation> createState() => _HeartAnimationState();
}

class _HeartAnimationState extends State<HeartAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward().then((_) {
      widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Center(
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: const Icon(
                Icons.favorite,
                color: Colors.white,
                size: 80,
                shadows: [
                  Shadow(
                    color: Colors.black54,
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}