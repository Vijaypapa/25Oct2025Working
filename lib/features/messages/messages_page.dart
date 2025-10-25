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
    return Scaffold(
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
            Tab(text: 'Requests'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MessagesTab(),
          _RequestsTab(),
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

class _RequestsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingRequests = ref.watch(pendingRequestsProvider);
    final pendingConnections = ref.watch(pendingConnectionsProvider);
    final blockedUserIds = ref.watch(blockedUsersProvider);

    // Filter out blocked users from requests
    final filteredRequests = pendingRequests.where((user) => !blockedUserIds.contains(user.id)).toList();
    final filteredConnections = pendingConnections.where((user) => !blockedUserIds.contains(user.id)).toList();

    if (filteredRequests.isEmpty && filteredConnections.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_add_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No requests yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            Text(
              'When someone sends you a request, it will appear here',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1));
      },
      child: ListView(
        children: [
          if (filteredRequests.isNotEmpty) ...[
            _SectionHeader(
              title: 'Your Requests',
              subtitle: 'People you\'ve sent requests to',
            ),
            ...filteredRequests.map((user) => _RequestListItem(user: user)),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestListItem extends ConsumerWidget {
  final UserProfile user;

  const _RequestListItem({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          // User info section - Optimized for space
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            leading: Container(
              width: 44,
              height: 44,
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
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    user.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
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
                user.bio ?? 'Want to connect with you',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          // Action buttons section - More compact
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                // Decline button
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: () => _declineRequest(context, ref),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey,
                        side: const BorderSide(color: Colors.grey),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text('Ignore'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Accept button
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      onPressed: () => _acceptRequest(context, ref),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text('Add Back'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _acceptRequest(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Back'),
        content: Text('Add ${user.name} to your connections?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Remove from pending requests
              final pendingRequests = ref.read(pendingRequestsProvider.notifier);
              final currentPending = ref.read(pendingRequestsProvider);
              pendingRequests.state = currentPending.where((u) => u.id != user.id).toList();

              // Add to connected users
              final connectedUsers = ref.read(connectedUsersProvider.notifier);
              final currentConnected = ref.read(connectedUsersProvider);
              if (!currentConnected.any((u) => u.id == user.id)) {
                connectedUsers.state = [...currentConnected, user];
              }

              // Initialize message list for this user
              final conversations = ref.read(chatConversationsProvider.notifier);
              final currentConversations = ref.read(chatConversationsProvider);
              if (!currentConversations.containsKey(user.id)) {
                conversations.state = {
                  ...currentConversations,
                  user.id: [],
                };
              }

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Connected with ${user.name}'),
                  backgroundColor: Colors.green,
                ),
              );

              // Navigate to chat screen
              _navigateToChat(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
            child: const Text('Add Back'),
          ),
        ],
      ),
    );
  }

  void _declineRequest(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ignore Connection'),
        content: Text('Ignore connection request from ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Remove from pending requests
              final pendingRequests = ref.read(pendingRequestsProvider.notifier);
              final currentPending = ref.read(pendingRequestsProvider);
              pendingRequests.state = currentPending.where((u) => u.id != user.id).toList();

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Ignored connection from ${user.name}'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Ignore'),
          ),
        ],
      ),
    );
  }

  void _navigateToChat(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(user: user),
      ),
    );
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