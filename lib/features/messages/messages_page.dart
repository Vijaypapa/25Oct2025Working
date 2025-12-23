import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/message.dart';
import '../../core/models/user_profile.dart';
import '../../core/providers.dart';
import 'chat_screen.dart';

class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({super.key});

  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends ConsumerState<MessagesPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Navigate to NearbyPage (home) when back button is pressed
        ref.read(currentTabIndexProvider.notifier).state = 0;
        return false; // Prevent default back behavior
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'Chat',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          automaticallyImplyLeading: false,
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.black,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.normal,
              fontSize: 16,
            ),
            tabs: const [
              Tab(text: 'Messages'),
              Tab(text: 'Reactions'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _MessagesTab(),
            _ReactionsTab(),
          ],
        ),
      ),
    );
  }
}

class _ReactionsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reactionMessages = ref.watch(reactionMessagesProvider);
    final blockedUserIds = ref.watch(blockedUsersProvider);

    // Filter out blocked users and limit to 8-10 items
    final filteredReactions = reactionMessages
        .where((reaction) => !blockedUserIds.contains(reaction.senderId))
        .take(8)
        .toList();

    if (filteredReactions.isEmpty) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8F9FA),
              Color(0xFFE9ECEF),
            ],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.emoji_emotions_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No reactions yet',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.0),
                child: Text(
                  'When someone reacts to your messages, it will appear here',
                  style: TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF8F9FA),
            Color(0xFFE9ECEF),
          ],
        ),
      ),
      child: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: filteredReactions.length,
          itemBuilder: (context, index) {
            final reaction = filteredReactions[index];
            final sender = ref.watch(userProfileProvider(reaction.senderId));

            return sender.when(
              data: (user) => _ReactionListItem(
                user: user,
                reaction: reaction,
              ),
              loading: () => const _ReactionShimmerItem(),
              error: (error, stack) => const SizedBox.shrink(),
            );
          },
        ),
      ),
    );
  }
}

class _ReactionListItem extends ConsumerWidget {
  final UserProfile user;
  final Message reaction;

  const _ReactionListItem({
    required this.user,
    required this.reaction,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEmojiReaction = _isEmojiReaction(reaction.content);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatScreen(user: user),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    image: user.photos.isNotEmpty
                        ? DecorationImage(
                      image: NetworkImage(user.photos.first),
                      fit: BoxFit.cover,
                    )
                        : const DecorationImage(
                      image: AssetImage('assets/default_avatar.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Content - Optimized and compact
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // User name with verification badge
                      Row(
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(width: 6),
                          if (user.isVerified)
                            const Icon(Icons.verified, color: Colors.blue, size: 16),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Reaction content - small and compact
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isEmojiReaction ? const Color(0xFFF0F4FF) : const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              reaction.content,
                              style: TextStyle(
                                fontSize: isEmojiReaction ? 16 : 13,
                                color: isEmojiReaction ? const Color(0xFF667EEA) : Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 4),
                      Text(
                        _formatTime(reaction.timestamp),
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isEmojiReaction(String content) {
    final emojiRegex = RegExp(
      r'(\p{Emoji_Presentation}|\p{Emoji}\uFE0F)',
      unicode: true,
    );
    return emojiRegex.hasMatch(content) && content.length <= 4;
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.day}/${timestamp.month}';
    }
  }
}

class _ReactionShimmerItem extends StatelessWidget {
  const _ReactionShimmerItem();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 100,
                  height: 14,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 8),
                Container(
                  width: 80,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 50,
                  height: 10,
                  color: Colors.grey.shade300,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessagesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectedUsers = ref.watch(connectedUsersProvider);
    final favouriteUserIds = ref.watch(favouriteUsersProvider);
    final blockedUserIds = ref.watch(blockedUsersProvider);

    if (connectedUsers.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No messages yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            Text(
              'Connect with people to start chatting!',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Filter out blocked users
    final filteredUsers = connectedUsers.where((user) =>
    !blockedUserIds.contains(user.id)).toList();

    if (filteredUsers.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.block, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No available chats',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            Text(
              'All your connections are currently blocked',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Sort chats: favourites first, then by last message time
    final sortedChats = List<UserProfile>.from(filteredUsers)
      ..sort((a, b) {
        final aIsFavourite = favouriteUserIds.contains(a.id);
        final bIsFavourite = favouriteUserIds.contains(b.id);

        if (aIsFavourite && !bIsFavourite) return -1;
        if (!aIsFavourite && bIsFavourite) return 1;

        // Get last messages for both users
        final aMessages = ref.read(userMessagesProvider(a.id));
        final bMessages = ref.read(userMessagesProvider(b.id));

        if (aMessages.isNotEmpty && bMessages.isNotEmpty) {
          return bMessages.last.timestamp.compareTo(aMessages.last.timestamp);
        }
        if (aMessages.isNotEmpty) return -1;
        if (bMessages.isNotEmpty) return 1;

        return 0;
      });

    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1));
      },
      child: ListView.builder(
        itemCount: sortedChats.length,
        itemBuilder: (context, index) {
          final user = sortedChats[index];
          final isFavourite = favouriteUserIds.contains(user.id);
          final userMessages = ref.watch(userMessagesProvider(user.id));
          final lastMessage = userMessages.isNotEmpty ? userMessages.last : null;
          final unreadCount = userMessages.where((msg) =>
          msg.senderId != 'current_user_id' && !msg.isRead).length;

          return _ChatListItem(
            user: user,
            isFavourite: isFavourite,
            lastMessage: lastMessage,
            unreadCount: unreadCount,
            onFavouriteToggle: () => _toggleFavourite(ref, user.id),
          );
        },
      ),
    );
  }

  void _toggleFavourite(WidgetRef ref, String userId) {
    final favourites = ref.read(favouriteUsersProvider.notifier);
    final isCurrentlyFavourite = ref.read(favouriteUsersProvider).contains(userId);

    if (isCurrentlyFavourite) {
      favourites.state = favourites.state.where((id) => id != userId).toList();
    } else {
      favourites.state = [...favourites.state, userId];
    }
  }
}

class _ChatListItem extends ConsumerWidget {
  final UserProfile user;
  final bool isFavourite;
  final Message? lastMessage;
  final int unreadCount;
  final VoidCallback onFavouriteToggle;

  const _ChatListItem({
    required this.user,
    required this.isFavourite,
    required this.lastMessage,
    required this.unreadCount,
    required this.onFavouriteToggle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        leading: Stack(
          children: [
            // Rectangular avatar - Smaller for more compact layout
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: user.photos.isNotEmpty
                    ? DecorationImage(
                  image: NetworkImage(user.photos.first),
                  fit: BoxFit.cover,
                )
                    : const DecorationImage(
                  image: AssetImage('assets/default_avatar.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Favourite indicator
            if (isFavourite)
              Positioned(
                top: -2,
                left: -2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.amber,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.star, color: Colors.white, size: 10),
                ),
              ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                user.name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: unreadCount > 0 ? Colors.black : Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            if (user.isVerified)
              const Icon(Icons.verified, color: Colors.blue, size: 16),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            lastMessage?.content ?? user.bio ?? 'Say hello!',
            style: TextStyle(
              color: unreadCount > 0 ? Colors.black87 : Colors.grey[600],
              fontWeight: unreadCount > 0 ? FontWeight.w500 : FontWeight.normal,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: _buildMessageTrailing(),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(user: user),
            ),
          );
        },
        onLongPress: () => _showChatOptions(context, ref),
      ),
    );
  }

  Widget _buildMessageTrailing() {
    return SizedBox(
      width: 60,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (lastMessage != null)
            Text(
              _formatTime(lastMessage!.timestamp),
              style: TextStyle(
                color: unreadCount > 0 ? Colors.black87 : Colors.grey[600],
                fontSize: 11,
                fontWeight: unreadCount > 0 ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          const SizedBox(height: 4),
          // Unread message badge
          if (unreadCount > 0)
            Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  unreadCount > 9 ? '9+' : unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(timestamp.year, timestamp.month, timestamp.day);

    if (messageDay == today) {
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (messageDay == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${timestamp.day}/${timestamp.month}';
    }
  }

  void _showChatOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                isFavourite ? Icons.star : Icons.star_border,
                color: isFavourite ? Colors.amber : Colors.grey,
              ),
              title: Text(isFavourite ? 'Remove from Favourites' : 'Add to Favourites'),
              onTap: () {
                Navigator.pop(context);
                onFavouriteToggle();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isFavourite ? 'Removed from favourites' : 'Added to favourites'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.block, color: Colors.red),
              title: const Text('Block User'),
              onTap: () {
                Navigator.pop(context);
                _showBlockConfirmation(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.report, color: Colors.orange),
              title: const Text('Report User'),
              onTap: () {
                Navigator.pop(context);
                _showReportDialog(context);
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }

  void _showBlockConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block User'),
        content: Text('Block ${user.name}? You will no longer see their messages.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final blocked = ref.read(blockedUsersProvider.notifier);
              blocked.state = [...blocked.state, user.id];

              // Also remove from connected users if blocked
              final connectedUsers = ref.read(connectedUsersProvider.notifier);
              final currentConnected = ref.read(connectedUsersProvider);
              connectedUsers.state = currentConnected.where((u) => u.id != user.id).toList();

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Blocked ${user.name}')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report User'),
        content: const Text('Please select a reason for reporting:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report submitted successfully')),
              );
            },
            child: const Text('Submit Report'),
          ),
        ],
      ),
    );
  }
}
