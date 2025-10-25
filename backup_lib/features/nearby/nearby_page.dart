import 'package:flutter/material.dart';
import 'package:chattrix/core/models/user_profile.dart';
import 'package:chattrix/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattrix/features/messages/chat_screen.dart';
import '../common/theme_toggle.dart';

class NearbyPage extends ConsumerStatefulWidget {
  const NearbyPage({super.key});

  @override
  ConsumerState<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends ConsumerState<NearbyPage> with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _showNearYou = false;
  Offset _position = Offset.zero;
  double _angle = 0.0;
  bool _isSwiping = false;
  double _scale = 1.0;
  bool _showImageFullscreen = false;
  String? _fullscreenImageUrl;

  final List<UserProfile> _profiles = [
    UserProfile(
      id: '1',
      name: 'Emma',
      age: 23,
      bio: 'Adventure seeker and coffee lover ☕',
      photos: ['https://images.unsplash.com/photo-1494790108755-2616b612b786?w=1000'],
      interests: ['Hiking', 'Photography', 'Coffee'],
      distance: 1.2,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: true,
      location: 'New York',
      tags: ['Adventurous', 'Creative'],
      profession: 'Photographer',
      company: 'Freelance',
      education: 'Art School',
      isFavourite: false,
      isBlocked: false,
    ),
    UserProfile(
      id: '2',
      name: 'Alex',
      age: 28,
      bio: 'Software developer who loves hiking and coding',
      photos: ['https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=1000'],
      interests: ['Coding', 'Hiking', 'Gaming'],
      distance: 2.5,
      isOnline: false,
      lastSeen: DateTime.now().subtract(const Duration(hours: 2)),
      isVerified: true,
      location: 'San Francisco',
      tags: ['Techie', 'Hiker'],
      profession: 'Software Engineer',
      company: 'Google',
      education: 'Stanford',
      isFavourite: false,
      isBlocked: false,
    ),
    UserProfile(
      id: '3',
      name: 'Sophia',
      age: 25,
      bio: 'Artist and yoga enthusiast 🎨',
      photos: ['https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=1000'],
      interests: ['Painting', 'Yoga', 'Travel'],
      distance: 0.8,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: false,
      location: 'Los Angeles',
      tags: ['Artist', 'Yogi'],
      profession: 'Graphic Designer',
      company: 'Creative Studio',
      education: 'Art Institute',
      isFavourite: false,
      isBlocked: false,
    ),
    UserProfile(
      id: '4',
      name: 'Michael',
      age: 30,
      bio: 'Fitness coach and nutrition expert 💪',
      photos: ['https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=1000'],
      interests: ['Fitness', 'Nutrition', 'Sports'],
      distance: 3.2,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: true,
      location: 'Miami',
      tags: ['Fitness', 'Coach'],
      profession: 'Personal Trainer',
      company: 'FitLife Gym',
      education: 'Sports Science',
      isFavourite: false,
      isBlocked: false,
    ),
  ];

  void _toggleTheme() {
    final currentTheme = ref.read(themeModeProvider);
    ref.read(themeModeProvider.notifier).state =
    currentTheme == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }

  void _swipeLeft() {
    if (_currentIndex < _profiles.length - 1 && !_isSwiping) {
      setState(() {
        _isSwiping = true;
      });

      _animateSwipe(-MediaQuery.of(context).size.width).then((_) {
        setState(() {
          _currentIndex++;
          _position = Offset.zero;
          _angle = 0.0;
          _scale = 1.0;
          _isSwiping = false;
        });
      });
    }
  }

  void _swipeRight() {
    if (_currentIndex < _profiles.length - 1 && !_isSwiping) {
      setState(() {
        _isSwiping = true;
      });

      _animateSwipe(MediaQuery.of(context).size.width).then((_) {
        setState(() {
          _currentIndex++;
          _position = Offset.zero;
          _angle = 0.0;
          _scale = 1.0;
          _isSwiping = false;
        });
      });
    }
  }

  void _refreshProfile() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex = 0;
        _position = Offset.zero;
        _angle = 0.0;
        _scale = 1.0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Refreshed profiles'),
          backgroundColor: Colors.blue,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _animateSwipe(double targetX) async {
    final duration = const Duration(milliseconds: 600);
    const curve = Curves.easeInOut;

    final controller = AnimationController(duration: duration, vsync: this);
    final animation = CurvedAnimation(parent: controller, curve: curve);

    final startX = _position.dx;
    final startAngle = _angle;
    final startScale = _scale;

    animation.addListener(() {
      setState(() {
        final progress = animation.value;
        _position = Offset(startX + (targetX - startX) * progress, -progress * 100);
        _angle = startAngle + (targetX.sign * 0.15 - startAngle) * progress;
        _scale = startScale - (startScale - 0.8) * progress;
      });
    });

    await controller.forward();
    controller.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isSwiping) return;

    setState(() {
      _position += details.delta;
      _angle = _position.dx * 0.003;
      _scale = 1.0 - (_position.dx.abs() / MediaQuery.of(context).size.width) * 0.2;

      if (_position.dx.abs() > 50) {
        _position = Offset(_position.dx, -_position.dx.abs() * 0.1);
      }
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isSwiping) return;

    const double swipeThreshold = 100.0;

    if (_position.dx.abs() > swipeThreshold) {
      if (_position.dx > 0) {
        _handleLike();
      } else {
        _swipeLeft();
      }
    } else {
      final controller = AnimationController(
        duration: const Duration(milliseconds: 400),
        vsync: this,
      );

      final animation = CurvedAnimation(parent: controller, curve: Curves.elasticOut);

      final startX = _position.dx;
      final startY = _position.dy;
      final startAngle = _angle;
      final startScale = _scale;

      animation.addListener(() {
        setState(() {
          final progress = animation.value;
          _position = Offset(startX * (1 - progress), startY * (1 - progress));
          _angle = startAngle * (1 - progress);
          _scale = startScale + (1.0 - startScale) * progress;
        });
      });

      controller.forward().then((_) => controller.dispose());
    }
  }

  void _showHyperSurge() {
    final isDarkMode = ref.read(isDarkModeProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.bolt, color: Colors.orange[400]),
            const SizedBox(width: 8),
            Text('HYPERSURGE', style: TextStyle(color: Colors.orange[400], fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text('Boost your profile visibility for 30 minutes! Get 10x more views and matches.',
            style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey[700])),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Later', style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[400]),
            child: const Text('Activate', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _sendMessage(UserProfile user) {
    try {
      print('Sending message to ${user.name}'); // Debug print

      // Add user to connected users
      final connectedUsersNotifier = ref.read(connectedUsersProvider.notifier);
      connectedUsersNotifier.addUser(user);

      // Also add to chat conversations if not exists
      final conversationsNotifier = ref.read(chatConversationsProvider.notifier);
      final currentConversations = ref.read(chatConversationsProvider);

      if (!currentConversations.containsKey(user.id)) {
        conversationsNotifier.state = {
          ...currentConversations,
          user.id: [],
        };
      }

// Show success message
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Connected with ${user.name}!\nYou can now chat with them.'),
//           backgroundColor: Colors.green,
//           duration: const Duration(seconds: 3),
//         ),
//       );

      // Navigate to chat screen
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ChatScreen(user: user),
        ),
      ).then((_) {
        // After returning from chat, move to next profile
        if (_currentIndex < _profiles.length - 1) {
          setState(() {
            _currentIndex++;
          });
        }
      });

    } catch (e) {
      print('Error in _sendMessage: $e'); // Debug print
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error connecting: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _handleLike() {
    try {
      final currentProfile = _profiles[_currentIndex];
      final connectedUsersNotifier = ref.read(connectedUsersProvider.notifier);
      connectedUsersNotifier.addUser(currentProfile);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Liked ${currentProfile.name}'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
        ),
      );

      _swipeRight();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error liking: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showFullscreenImage(String imageUrl) {
    setState(() {
      _showImageFullscreen = true;
      _fullscreenImageUrl = imageUrl;
    });
  }

  void _hideFullscreenImage() {
    setState(() {
      _showImageFullscreen = false;
      _fullscreenImageUrl = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(isDarkModeProvider);

    if (_showImageFullscreen && _fullscreenImageUrl != null) {
      return _buildFullscreenImage();
    }

    if (_showNearYou) {
      return _buildNearYouPage();
    }

    final currentProfile = _profiles[_currentIndex];

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 2,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _TabButton(
              text: 'Swipe',
              isActive: !_showNearYou,
              onTap: () => setState(() => _showNearYou = false),
              isDarkMode: isDarkMode,
            ),
            const SizedBox(width: 30),
            _TabButton(
              text: 'Near you',
              isActive: _showNearYou,
              onTap: () => setState(() => _showNearYou = true),
              isDarkMode: isDarkMode,
            ),
          ],
        ),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: Icon(Icons.bolt, color: Colors.orange[400]),
            onPressed: _showHyperSurge,
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: isDarkMode
                  ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF1A1A1A),
                  const Color(0xFF121212),
                ],
              )
                  : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFF8F9FA),
                  const Color(0xFFE9ECEF),
                ],
              ),
            ),
          ),

          if (_currentIndex < _profiles.length - 1)
            Center(
              child: Opacity(
                opacity: 0.2,
                child: Transform.scale(
                  scale: 0.85,
                  child: _ProfileCard(
                    profile: _profiles[_currentIndex + 1],
                    isDarkMode: isDarkMode,
                    onImageTap: _showFullscreenImage,
                  ),
                ),
              ),
            ),

          GestureDetector(
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              child: Transform.translate(
                offset: _position,
                child: Transform.rotate(
                  angle: _angle,
                  child: Transform.scale(
                    scale: _scale,
                    child: _ProfileCard(
                      profile: currentProfile,
                      isDarkMode: isDarkMode,
                      onImageTap: _showFullscreenImage,
                    ),
                  ),
                ),
              ),
            ),
          ),

          if (_position.dx.abs() > 10 && !_isSwiping)
            Positioned(
              top: MediaQuery.of(context).size.height * 0.4,
              left: _position.dx > 0 ? 40 : null,
              right: _position.dx < 0 ? 40 : null,
              child: AnimatedOpacity(
                opacity: (_position.dx.abs() / 200).clamp(0.0, 1.0),
                duration: const Duration(milliseconds: 150),
                child: _SwipeIndicator(isLike: _position.dx > 0),
              ),
            ),

          Positioned(
            right: 20,
            top: MediaQuery.of(context).size.height * 0.3,
            bottom: MediaQuery.of(context).size.height * 0.3,
            child: _VerticalActionButtons(
              onRefresh: _isSwiping ? null : _refreshProfile,
              onDislike: _isSwiping ? null : _swipeLeft,
              onLike: _isSwiping ? null : _handleLike,
              onMessage: _isSwiping ? null : () {
                print('Message button tapped for ${currentProfile.name}'); // Debug print
                _sendMessage(currentProfile);
              },
              isSwiping: _isSwiping,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullscreenImage() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          GestureDetector(
            onTap: _hideFullscreenImage,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              child: Image.network(
                _fullscreenImageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Icon(Icons.error, color: Colors.white, size: 50),
                ),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            top: 50,
            right: 20,
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, color: Colors.white, size: 30),
              ),
              onPressed: _hideFullscreenImage,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearYouPage() {
    final isDarkMode = ref.watch(isDarkModeProvider);

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 2,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _TabButton(
              text: 'Swipe',
              isActive: !_showNearYou,
              onTap: () => setState(() => _showNearYou = false),
              isDarkMode: isDarkMode,
            ),
            const SizedBox(width: 30),
            _TabButton(
              text: 'Near you',
              isActive: _showNearYou,
              onTap: () => setState(() => _showNearYou = true),
              isDarkMode: isDarkMode,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: isDarkMode ? Colors.amber : Colors.grey[700],
            ),
            onPressed: _toggleTheme,
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
                Icons.location_on,
                size: 80,
                color: isDarkMode ? Colors.orange.withOpacity(0.5) : Colors.orange.withOpacity(0.5)
            ),
            const SizedBox(height: 20),
            Text(
                'Near You Feature',
                style: TextStyle(
                    color: isDarkMode ? Colors.orange[200] : Colors.orange[800],
                    fontSize: 24,
                    fontWeight: FontWeight.bold
                )
            ),
            const SizedBox(height: 10),
            Text(
                'Coming Soon...',
                style: TextStyle(
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    fontSize: 16
                )
            ),
          ],
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String text;
  final bool isActive;
  final VoidCallback onTap;
  final bool isDarkMode;

  const _TabButton({
    required this.text,
    required this.isActive,
    required this.onTap,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? (isDarkMode ? Colors.orange.withOpacity(0.3) : Colors.orange.withOpacity(0.2))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? (isDarkMode ? Colors.orange : Colors.orange)
                : Colors.transparent,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isActive
                ? (isDarkMode ? Colors.orange[200] : Colors.orange[800])
                : (isDarkMode ? Colors.grey[400] : Colors.grey[600]),
            fontSize: 16,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final UserProfile profile;
  final bool isDarkMode;
  final Function(String) onImageTap;

  const _ProfileCard({
    required this.profile,
    required this.isDarkMode,
    required this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      child: Stack(
        children: [
          GestureDetector(
            onTap: () => onImageTap(profile.photos.first),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              child: Image.network(
                profile.photos.isNotEmpty ? profile.photos.first : 'https://via.placeholder.com/1000',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) => _buildErrorPlaceholder(isDarkMode),
                loadingBuilder: (context, child, loadingProgress) =>
                loadingProgress == null ? child : _buildLoadingPlaceholder(isDarkMode),
              ),
            ),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    isDarkMode ? Colors.black.withOpacity(0.9) : Colors.black.withOpacity(0.8),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 40,
            left: 20,
            right: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${profile.name}, ${profile.age}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (profile.isVerified)
                      Icon(Icons.verified, color: Colors.blue[300], size: 28),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  profile.location ?? 'Location not set',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 20,
                    shadows: const [Shadow(blurRadius: 5, color: Colors.black)],
                  ),
                ),
                const SizedBox(height: 15),

                Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.white.withOpacity(0.8), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${profile.distance.toStringAsFixed(1)} km away',
                      style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16),
                    ),
                    const Spacer(),
                    if (profile.isOnline)
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('Online', style: TextStyle(color: Colors.green[300], fontSize: 16)),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                if (profile.tags.isNotEmpty)
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: profile.tags.map((tag) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.orange.withOpacity(0.8), Colors.orangeAccent.withOpacity(0.8)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )).toList(),
                  ),

                if (profile.interests.isNotEmpty) ...[
                  const SizedBox(height: 15),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: profile.interests.take(3).map((interest) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        interest,
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    )).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorPlaceholder(bool isDarkMode) {
    return Container(
      color: isDarkMode ? const Color(0xFF2D2D2D) : const Color(0xFFE9ECEF),
      child: Center(
        child: Icon(Icons.person, size: 80, color: isDarkMode ? Colors.grey[600] : Colors.grey[400]),
      ),
    );
  }

  Widget _buildLoadingPlaceholder(bool isDarkMode) {
    return Container(
      color: isDarkMode ? const Color(0xFF2D2D2D) : const Color(0xFFE9ECEF),
      child: Center(
        child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Colors.orange[400])),
      ),
    );
  }
}

class _VerticalActionButtons extends StatelessWidget {
  final VoidCallback? onRefresh;
  final VoidCallback? onDislike;
  final VoidCallback? onLike;
  final VoidCallback? onMessage;
  final bool isSwiping;

  const _VerticalActionButtons({
    required this.onRefresh,
    required this.onDislike,
    required this.onLike,
    required this.onMessage,
    required this.isSwiping,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _TrendyBubbleButton(
          icon: Icons.restart_alt,
          gradient: [Colors.grey.shade600, Colors.grey.shade800],
          onTap: onRefresh,
          isDisabled: isSwiping,
          size: 60,
        ),
        const SizedBox(height: 25),
        _TrendyBubbleButton(
          icon: Icons.remove_circle_outline,
          gradient: [Colors.red.shade600, Colors.red.shade800],
          onTap: onDislike,
          isDisabled: isSwiping,
          size: 70,
        ),
        const SizedBox(height: 25),
        _TrendyBubbleButton(
          icon: Icons.favorite_border,
          gradient: [Colors.pink.shade400, Colors.pink.shade600],
          onTap: onLike,
          isDisabled: isSwiping,
          size: 70,
        ),
        const SizedBox(height: 25),
        _TrendyBubbleButton(
          icon: Icons.chat_bubble_outline,
          gradient: [Colors.purple.shade500, Colors.purple.shade700],
          onTap: onMessage,
          isDisabled: isSwiping,
          size: 60,
        ),
      ],
    );
  }
}

class _TrendyBubbleButton extends StatelessWidget {
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback? onTap;
  final bool isDisabled;
  final double size;

  const _TrendyBubbleButton({
    required this.icon,
    required this.gradient,
    required this.onTap,
    required this.isDisabled,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDisabled ? [Colors.grey.shade500, Colors.grey.shade700] : gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            if (!isDisabled)
              BoxShadow(
                color: gradient.first.withOpacity(0.4),
                blurRadius: 15,
                spreadRadius: 3,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: size * 0.5,
        ),
      ),
    );
  }
}

class _SwipeIndicator extends StatelessWidget {
  final bool isLike;

  const _SwipeIndicator({required this.isLike});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isLike
              ? [Colors.green.withOpacity(0.9), Colors.lightGreen]
              : [Colors.red.withOpacity(0.9), Colors.redAccent],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLike ? Icons.favorite : Icons.close,
            color: Colors.white,
            size: 28,
          ),
          const SizedBox(width: 8),
          Text(
            isLike ? 'LIKE' : 'NOPE',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}