import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import '../../core/models/user_profile.dart';
import '../nearby/nearby_page.dart'; // Import your nearby page

// Provider for favorite users
import '../user_profile_page/user_profile_page.dart';

final favoriteUsersProvider = StateNotifierProvider<FavoriteUsersNotifier, List<UserProfile>>((ref) {
  return FavoriteUsersNotifier();
});

class FavoriteUsersNotifier extends StateNotifier<List<UserProfile>> {
  FavoriteUsersNotifier() : super([]);

  void addToFavorites(UserProfile user) {
    if (!state.any((u) => u.id == user.id)) {
      state = [user, ...state];
    }
  }

  void removeFromFavorites(String userId) {
    state = state.where((user) => user.id != userId).toList();
  }

  bool isFavorite(String userId) {
    return state.any((user) => user.id == userId);
  }
}

class ChatScreen extends ConsumerStatefulWidget {
  final UserProfile user;

  const ChatScreen({super.key, required this.user});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();
  bool _showEmojiPicker = false;
  bool _hasSentMessage = false;
  late AnimationController _animationController;
  bool _isInitialAnimationComplete = false;
  bool _isAutoScrolling = false;

  // WhatsApp background image URL
  final String _backgroundImageUrl = 'https://drive.google.com/file/d/1UQ9SncEjo3owb5RbzC7URId3guMkmbdQ/view?usp=drive_link';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _addSampleMessages();
    _startInitialAnimation();
  }

  void _startInitialAnimation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Start with messages visible from the beginning (top of last 20 messages)
      if (_scrollController.hasClients) {
        // Scroll to the beginning of the last 20 messages
        _scrollController.jumpTo(0);

        // Start auto-scroll after a brief delay
        Future.delayed(const Duration(milliseconds: 500), () {
          _startAutoScroll();
        });
      }

      _animationController.forward().then((_) {
        setState(() {
          _isInitialAnimationComplete = true;
        });
      });
    });
  }

  void _startAutoScroll() {
    if (!_scrollController.hasClients) return;

    setState(() {
      _isAutoScrolling = true;
    });

    // Smooth auto-scroll to the bottom (1-1.5 seconds)
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 1200), // 1.2 seconds
      curve: Curves.easeInOut,
    ).then((_) {
      setState(() {
        _isAutoScrolling = false;
      });
    });
  }

  void _addSampleMessages() {
    final sampleMessages = [
      ChatMessage(
        text: "Hey there! 👋 How's your day going?",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
      ),
      ChatMessage(
        text: "It's going great! Just finished some work. How about you?",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 44)),
      ),
      ChatMessage(
        text: "Pretty good! Just got back from a walk in the park 🌳",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 43)),
      ),
      ChatMessage(
        text: "That sounds lovely! Which park did you go to?",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 42)),
      ),
      ChatMessage(
        text: "The central park near my place. The weather was perfect today!",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 41)),
      ),
      ChatMessage(
        text: "I really need to visit that park sometime. Heard it's beautiful!",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 40)),
      ),
      ChatMessage(
        text: "You should! We could go together sometime 😊",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 39)),
      ),
      ChatMessage(
        text: "I'd love that! How about this weekend?",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 38)),
      ),
      ChatMessage(
        text: "Sounds perfect! Saturday morning works for me 🌅",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 37)),
      ),
      ChatMessage(
        text: "Great! Let's meet at 9 AM at the main entrance",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 36)),
      ),
      ChatMessage(
        text: "Deal! Don't forget to bring your camera 📸",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 35)),
      ),
      ChatMessage(
        text: "I won't! Can't wait to capture some beautiful moments",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 34)),
      ),
      ChatMessage(
        text: "By the way, have you tried that new café nearby?",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 33)),
      ),
      ChatMessage(
        text: "Not yet! Is it good?",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 32)),
      ),
      ChatMessage(
        text: "Amazing! Their coffee is fantastic and the ambiance is so cozy",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 31)),
      ),
      ChatMessage(
        text: "We should go there after our walk on Saturday!",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      ChatMessage(
        text: "Perfect plan! ☕️",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 29)),
      ),
      ChatMessage(
        text: "I'm really looking forward to it!",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 28)),
      ),
      ChatMessage(
        text: "Me too! It's going to be a wonderful day 🌟",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 27)),
      ),
      ChatMessage(
        text: "But I really forgot to open instagram 😅",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
      ),
      ChatMessage(
        text: "How can I help you",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 24)),
      ),
      ChatMessage(
        text: "And not able to chat or reply you instantly",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 23)),
      ),
      ChatMessage(
        text: "No you don't have to do anything",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 22)),
      ),
      ChatMessage(
        text: "Open Instagram more often if you want to chat",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 21)),
      ),
      ChatMessage(
        text: "I thought if we can talk some time like once in a week so we can discuss in a single call",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 20)),
      ),
      ChatMessage(
        text: "But it's my thought only",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 19)),
      ),
      ChatMessage(
        text: "I prefer chat 💬",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 18)),
      ),
      ChatMessage(
        text: "Okay dear 👌",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 17)),
      ),
      ChatMessage(
        text: "Let's catch up tomorrow! 🎉",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 16)),
      ),
      ChatMessage(
        text: "Sounds good to me! 😊",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      ChatMessage(
        text: "Great! Looking forward to it! 🌟",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 14)),
      ),
      ChatMessage(
        text: "What time works for you?",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 13)),
      ),
      ChatMessage(
        text: "How about 7 PM?",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
      ),
      ChatMessage(
        text: "Perfect! See you then! 👋",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 11)),
      ),
      ChatMessage(
        text: "Don't forget to bring your energy! ⚡",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      ChatMessage(
        text: "Haha, I never do! 😄",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 9)),
      ),
      ChatMessage(
        text: "By the way, have you seen the new update?",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 8)),
      ),
      ChatMessage(
        text: "Not yet, what's new?",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 7)),
      ),
      ChatMessage(
        text: "Lots of cool features! I'll show you tomorrow 🚀",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 6)),
      ),
      ChatMessage(
        text: "Can't wait! 🤩",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      ChatMessage(
        text: "Me neither! It's going to be fun",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
      ),
      ChatMessage(
        text: "Alright, I need to head out now. Talk to you later!",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
      ),
      ChatMessage(
        text: "Sure, take care! 👋",
        isSentByMe: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
      ChatMessage(
        text: "You too! Bye for now 😊",
        isSentByMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
    ];

    // Take only the last 20 messages
    final totalMessages = sampleMessages.length;
    final startIndex = totalMessages > 20 ? totalMessages - 20 : 0;
    _messages.addAll(sampleMessages.sublist(startIndex));
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // In chat_screen.dart
  void _navigateToUserProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserProfilePage(user: widget.user),
      ),
    );
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isSentByMe: true,
        timestamp: DateTime.now(),
      ));
      _messageController.clear();
      _showEmojiPicker = false;
      _hasSentMessage = true;
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _toggleEmojiPicker() {
    setState(() {
      _showEmojiPicker = !_showEmojiPicker;
    });
  }

  void _addEmoji(String emoji) {
    _messageController.text += emoji;
  }

  void _navigateBack() {
    Navigator.pop(context, _hasSentMessage);
  }

  // Three dots menu options
  void _showMenuOptions() {
    final isFavorite = ref.read(favoriteUsersProvider.notifier).isFavorite(widget.user.id);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true, // Add this to make it scrollable
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with user info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[200]!),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage(widget.user.photos.first),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user.name,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            'Chat Options',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Scrollable options
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6, // Limit height
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Profile option
                      _MenuOption(
                        icon: Icons.person_outline_rounded,
                        title: 'View Profile',
                        subtitle: 'See ${widget.user.name}\'s complete profile',
                        onTap: () {
                          Navigator.pop(context);
                          _navigateToUserProfile();
                        },
                      ),

                      // Favorite/Unfavorite option
                      _MenuOption(
                        icon: isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        title: isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
                        subtitle: isFavorite ? 'Remove from your favorites' : 'Save this conversation to favorites',
                        color: isFavorite ? Colors.red : null,
                        onTap: () {
                          Navigator.pop(context);
                          if (isFavorite) {
                            _removeFromFavorites();
                          } else {
                            _addToFavorites();
                          }
                        },
                      ),

                      // Mute notifications
                      _MenuOption(
                        icon: Icons.notifications_off_outlined,
                        title: 'Mute Notifications',
                        subtitle: 'Stop receiving notifications from ${widget.user.name}',
                        onTap: () {
                          Navigator.pop(context);
                          _muteNotifications();
                        },
                      ),

                      // Search in chat
                      _MenuOption(
                        icon: Icons.search_rounded,
                        title: 'Search in Chat',
                        subtitle: 'Find specific messages in this conversation',
                        onTap: () {
                          Navigator.pop(context);
                          _searchInChat();
                        },
                      ),

                      // Export chat as PDF
                      _MenuOption(
                        icon: Icons.file_download_outlined,
                        title: 'Export Chat as PDF',
                        subtitle: 'Save this conversation as PDF file',
                        onTap: () {
                          Navigator.pop(context);
                          _exportChatAsPdf();
                        },
                      ),

                      // Clear chat
                      _MenuOption(
                        icon: Icons.delete_outline_rounded,
                        title: 'Clear Chat',
                        subtitle: 'Delete all messages in this conversation',
                        color: Colors.orange,
                        onTap: () {
                          Navigator.pop(context);
                          _clearChat();
                        },
                      ),

                      // Block user - Moved up and made more prominent
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red[100]!),
                        ),
                        child: _MenuOption(
                          icon: Icons.block_rounded,
                          title: 'Block User',
                          subtitle: 'Block ${widget.user.name} and stop receiving messages',
                          color: Colors.red,
                          onTap: () {
                            Navigator.pop(context);
                            _blockUser();
                          },
                        ),
                      ),

                      // Report user
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red[100]!),
                        ),
                        child: _MenuOption(
                          icon: Icons.flag_outlined,
                          title: 'Report User',
                          subtitle: 'Report ${widget.user.name} for inappropriate behavior',
                          color: Colors.red,
                          onTap: () {
                            Navigator.pop(context);
                            _reportUser();
                          },
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Cancel button - Always visible at bottom
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[100],
                    foregroundColor: Colors.grey[700],
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _viewProfile() {
    _navigateToUserProfile(); // Use the same navigation method
  }

  void _addToFavorites() {
    ref.read(favoriteUsersProvider.notifier).addToFavorites(widget.user);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.user.name} added to favorites'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _removeFromFavorites() {
    ref.read(favoriteUsersProvider.notifier).removeFromFavorites(widget.user.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.user.name} removed from favorites'),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _muteNotifications() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notifications muted'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _searchInChat() {
    showSearch(
      context: context,
      delegate: _ChatSearchDelegate(_messages),
    );
  }

  Future<void> _exportChatAsPdf() async {
    try {
      // Request storage permission
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Storage permission is required to export chat'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Exporting chat as PDF...'),
            ],
          ),
        ),
      );

      // Create PDF document
      final pdf = pw.Document();

      // Add header page
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(
                  level: 0,
                  child: pw.Text(
                    'Chat with ${widget.user.name}',
                    style: const pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Exported on: ${DateTime.now().toString()}',
                  style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey),
                ),
                pw.Divider(),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Total Messages: ${_messages.length}',
                  style: const pw.TextStyle(fontSize: 14),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Conversation Summary:',
                  style: const pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'This PDF contains the complete chat history between you and ${widget.user.name}.',
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
            );
          },
        ),
      );

      // Add messages in batches
      for (int i = 0; i < _messages.length; i++) {
        final message = _messages[i];
        pdf.addPage(
          pw.Page(
            build: (pw.Context context) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    children: [
                      pw.Text(
                        message.isSentByMe ? 'You' : widget.user.name,
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          color: message.isSentByMe ? PdfColors.blue : PdfColors.purple,
                        ),
                      ),
                      pw.Spacer(),
                      pw.Text(
                        _formatTimeForPdf(message.timestamp),
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 8),
                  pw.Container(
                    width: double.infinity,
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      color: message.isSentByMe ? PdfColors.blue50 : PdfColors.grey100,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Text(
                      message.text,
                      style: const pw.TextStyle(fontSize: 12),
                    ),
                  ),
                  pw.SizedBox(height: 16),
                ],
              );
            },
          ),
        );
      }

      // Save PDF file
      final output = await getTemporaryDirectory();
      final file = File('${output.path}/chat_${widget.user.name}_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());

      // Move to downloads folder
      final downloadsDir = await getDownloadsDirectory();
      if (downloadsDir != null) {
        final newPath = '${downloadsDir.path}/Chat_${widget.user.name}_${DateTime.now().millisecondsSinceEpoch}.pdf';
        await file.copy(newPath);
        await file.delete(); // Delete temporary file

        // Close loading dialog
        if (mounted) {
          Navigator.pop(context);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Chat exported to Downloads folder'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () {
                // You can add functionality to open the PDF here
              },
            ),
          ),
        );
      } else {
        throw Exception('Could not access Downloads directory');
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) {
        Navigator.pop(context);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to export chat: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String _formatTimeForPdf(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')} ${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Chat'),
        content: const Text('Are you sure you want to delete all messages in this conversation? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _messages.clear();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Chat cleared'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text(
              'Clear',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _blockUser() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block User'),
        content: Text('Are you sure you want to block ${widget.user.name}? You will no longer receive messages from them.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Go back to previous screen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${widget.user.name} has been blocked'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text(
              'Block',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _reportUser() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report User'),
        content: const Text('Please select the reason for reporting this user:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('User reported successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = ref.watch(favoriteUsersProvider).any((user) => user.id == widget.user.id);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: _navigateBack,
        ),
        title: GestureDetector(
          onTap: _navigateToUserProfile,
          child: Row(
            children: [
              // Clickable Avatar
              GestureDetector(
                onTap: _navigateToUserProfile,
                child: CircleAvatar(
                  radius: 18,
                  backgroundImage: NetworkImage(widget.user.photos.first),
                ),
              ),
              const SizedBox(width: 12),
              // Clickable Name and Status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.user.name,
                      style: GoogleFonts.poppins(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _isAutoScrolling ? 'Reading messages...' : 'Active 23m ago',
                      style: GoogleFonts.inter(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          // Favorite star icon
          IconButton(
            icon: Icon(
              isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
              color: isFavorite ? Colors.amber : Colors.grey,
              size: 24,
            ),
            onPressed: () {
              if (isFavorite) {
                _removeFromFavorites();
              } else {
                _addToFavorites();
              }
            },
          ),
          if (_isAutoScrolling)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.grey[600]!),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.more_vert_rounded, color: Colors.black),
              onPressed: _showMenuOptions,
            ),
        ],
      ),
      body: Container(
        // WhatsApp-like background with the provided image
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(_backgroundImageUrl),
            fit: BoxFit.cover,
            // Add a slight color overlay to make messages more readable
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.03), // Very subtle overlay
              BlendMode.darken,
            ),
          ),
        ),
        child: Column(
          children: [
            // Messages list
            Expanded(
              child: Stack(
                children: [
                  _isInitialAnimationComplete
                      ? _buildMessagesList()
                      : _buildAnimatedMessagesList(),

                  // Overlay to prevent user interaction during auto-scroll
                  if (_isAutoScrolling)
                    Container(
                      color: Colors.transparent,
                    ),
                ],
              ),
            ),

            // Emoji picker
            if (_showEmojiPicker) _buildEmojiPicker(),

            // Message input (disabled during auto-scroll)
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: _messages.length,
      // Performance optimizations
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: false,
      cacheExtent: 1000, // Cache more items for smooth scrolling
      itemBuilder: (context, index) {
        final message = _messages[index];
        return ChatBubble(
          key: ValueKey('${message.timestamp.millisecondsSinceEpoch}-${message.text.hashCode}'),
          message: message,
          showAnimation: false,
        );
      },
    );
  }

  Widget _buildAnimatedMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        // Calculate delay based on index for staggered animation
        final delay = (index * 0.03).clamp(0.0, 0.6);

        return AnimatedChatBubble(
          message: _messages[index],
          animationController: _animationController,
          delay: delay,
        );
      },
    );
  }

  Widget _buildEmojiPicker() {
    final emojis = [
      '😀', '😂', '🥰', '😎', '🤩', '😍', '👍', '❤️', '🔥', '✨',
      '😊', '🙏', '🎉', '💕', '🤗', '😇', '🥺', '🙈', '💯', '🌟',
      '💖', '😜', '🤔', '🙄', '😏', '😒', '🥳', '😢', '😡', '🤯',
      '💔', '🤤', '😴', '🥶', '🤠', '😷', '🤧', '👋', '✌️', '🤞'
    ];

    return Container(
      height: 200,
      color: Colors.grey[50],
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: emojis.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => _addEmoji(emojis[index]),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.transparent,
              ),
              child: Text(
                emojis[index],
                style: const TextStyle(fontSize: 20),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Row(
        children: [
          // Emoji button
          IconButton(
            icon: Icon(
              Icons.emoji_emotions_outlined,
              color: _isAutoScrolling ? Colors.grey[400]! : Colors.grey[600],
            ),
            onPressed: _isAutoScrolling ? null : _toggleEmojiPicker,
          ),

          // Text field
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _isAutoScrolling ? Colors.grey[50]! : Colors.grey[100],
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: GoogleFonts.inter(
                        color: _isAutoScrolling ? Colors.grey[400]! : Colors.black,
                      ),
                      decoration: InputDecoration(
                        hintText: _isAutoScrolling ? 'Reading messages...' : 'Message...',
                        hintStyle: GoogleFonts.inter(
                          color: _isAutoScrolling ? Colors.grey[400]! : Colors.grey[600],
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      maxLines: 5,
                      minLines: 1,
                      enabled: !_isAutoScrolling,
                    ),
                  ),
                  // Attachment button
                  IconButton(
                    icon: Icon(
                        Icons.attach_file_rounded,
                        color: _isAutoScrolling ? Colors.grey[400]! : Colors.grey[600],
                        size: 20
                    ),
                    onPressed: _isAutoScrolling ? null : () {},
                  ),
                  // Camera button
                  IconButton(
                    icon: Icon(
                        Icons.camera_alt_rounded,
                        color: _isAutoScrolling ? Colors.grey[400]! : Colors.grey[600],
                        size: 20
                    ),
                    onPressed: _isAutoScrolling ? null : () {},
                  ),
                ],
              ),
            ),
          ),

          // Send button
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: _isAutoScrolling ? Colors.grey[400]! : const Color(0xFF0095F6),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 20
              ),
              onPressed: _isAutoScrolling ? null : _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedChatBubble extends StatelessWidget {
  final ChatMessage message;
  final AnimationController animationController;
  final double delay;

  const AnimatedChatBubble({
    super.key,
    required this.message,
    required this.animationController,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        // Create delayed animation
        final curvedAnimation = CurvedAnimation(
          parent: animationController,
          curve: Interval(
            delay,
            1.0,
            curve: Curves.easeOutCubic,
          ),
        );

        return FadeTransition(
          opacity: curvedAnimation,
          child: Transform.translate(
            offset: Offset(
              0.0,
              (1 - curvedAnimation.value) * 20, // Slide up effect
            ),
            child: child,
          ),
        );
      },
      child: ChatBubble(
        message: message,
        showAnimation: true,
      ),
    );
  }
}

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool showAnimation;

  const ChatBubble({
    super.key,
    required this.message,
    this.showAnimation = false,
  });

  @override
  Widget build(BuildContext context) {
    final senderColor = const Color(0xFFDCF8C6); // WhatsApp-like green for sent messages
    final receiverColor = Colors.white; // White for received messages

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: message.isSentByMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isSentByMe)
            Container(
              margin: const EdgeInsets.only(right: 8, top: 2),
              child: CircleAvatar(
                radius: 14,
                backgroundImage: NetworkImage('https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400'),
              ),
            ),

          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: message.isSentByMe ? senderColor : receiverColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: message.isSentByMe ? const Radius.circular(18) : const Radius.circular(4),
                  bottomRight: message.isSentByMe ? const Radius.circular(4) : const Radius.circular(18),
                ),
                border: message.isSentByMe ? null : Border.all(color: Colors.grey[300]!),
                boxShadow: showAnimation ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ] : [
                  // Subtle shadow for better visibility on background
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: GoogleFonts.inter(
                      color: Colors.black87,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatTime(message.timestamp),
                    style: GoogleFonts.inter(
                      color: Colors.grey[600],
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (message.isSentByMe)
            Container(
              margin: const EdgeInsets.only(left: 8, top: 2),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF34B7F1), // WhatsApp blue color
                size: 14,
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    return '${timestamp.day}/${timestamp.month} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}

class _MenuOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? color;
  final VoidCallback onTap;

  const _MenuOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true, // Make it more compact
      visualDensity: VisualDensity.compact, // Reduce visual density
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 36, // Slightly smaller
        height: 36,
        decoration: BoxDecoration(
          color: (color ?? Colors.grey[800])!.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: color ?? Colors.grey[700],
          size: 18, // Slightly smaller icon
        ),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14, // Slightly smaller font
          fontWeight: FontWeight.w500,
          color: color ?? Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.inter(
          fontSize: 11, // Slightly smaller font
          color: Colors.grey[600],
        ),
        maxLines: 1, // Single line to save space
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
    );
  }
}

class _ChatSearchDelegate extends SearchDelegate<String> {
  final List<ChatMessage> messages;

  _ChatSearchDelegate(this.messages);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    final results = messages
        .where((message) => message.text.toLowerCase().contains(query.toLowerCase()))
        .toList();

    if (results.isEmpty) {
      return const Center(
        child: Text('No messages found'),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final message = results[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: message.isSentByMe ? Colors.blue : Colors.grey,
            child: Text(
              message.isSentByMe ? 'You' : 'Them',
              style: const TextStyle(fontSize: 10, color: Colors.white),
            ),
          ),
          title: Text(message.text),
          subtitle: Text(_formatTime(message.timestamp)),
          onTap: () {
            close(context, message.text);
          },
        );
      },
    );
  }

  String _formatTime(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}

class ChatMessage {
  final String text;
  final bool isSentByMe;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isSentByMe,
    required this.timestamp,
  });
}