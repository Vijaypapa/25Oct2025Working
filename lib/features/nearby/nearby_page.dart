import 'package:flutter/material.dart';
import 'package:chattrix/core/models/user_profile.dart';
import 'package:chattrix/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattrix/features/messages/chat_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:chattrix/core/services/location_service.dart';
import 'package:chattrix/features/flash_connect/flash_connect_user_details_page.dart';
import 'package:chattrix/features/user_profile_page/user_profile_page.dart';
import 'package:chattrix/features/profile/profile_page.dart';
import 'package:permission_handler/permission_handler.dart' as permission_handler;
import 'package:latlong2/latlong.dart';
import 'dart:async';

class NearbyPage extends ConsumerStatefulWidget {
  const NearbyPage({super.key});

  @override
  ConsumerState<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends ConsumerState<NearbyPage> with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _showFlashConnect = false;
  Offset _position = Offset.zero;
  double _angle = 0.0;
  bool _isSwiping = false;
  double _scale = 1.0;
  bool _showImageFullscreen = false;
  String? _fullscreenImageUrl;
  final ScrollController _scrollController = ScrollController();
  bool _showActionButtons = true;
  bool _showReactionInput = false;
  final TextEditingController _reactionController = TextEditingController();
  final FocusNode _reactionFocusNode = FocusNode();
  bool _showEmojiPicker = false;
  StreamSubscription<Position>? _locationSubscription;
  bool _isLocationChecking = false;
  DateTime? _currentBackPressTime;
  bool _showExitPrompt = false;

  // Color themes for different users
  final List<ColorTheme> _colorThemes = [
    ColorTheme(
      primary: Color(0xFF8B5CF6),
      secondary: Color(0xFFF59E0B),
      gradient: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
    ),
    ColorTheme(
      primary: Color(0xFFEC4899),
      secondary: Color(0xFF06B6D4),
      gradient: [Color(0xFFEC4899), Color(0xFFDB2777)],
    ),
    ColorTheme(
      primary: Color(0xFF10B981),
      secondary: Color(0xFFF59E0B),
      gradient: [Color(0xFF10B981), Color(0xFF059669)],
    ),
    ColorTheme(
      primary: Color(0xFF3B82F6),
      secondary: Color(0xFFEF4444),
      gradient: [Color(0xFF3B82F6), Color(0xFF2563EB)],
    ),
  ];

  // Updated profiles with coordinates (mock data for demo)
  final List<UserProfile> _profiles = [
    UserProfile(
      id: '2',
      name: 'Sarah',
      age: 24,
      bio: 'Digital nomad exploring the world one city at a time 🌍 Passionate about technology, yoga, and meaningful connections. Currently working on my startup!',
      photos: ['https://images.unsplash.com/photo-1438761681033-6461ffad8d80?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80'],
      interests: ['Travel', 'Yoga', 'Writing', 'Technology', 'Startups', 'Meditation', 'Language Learning'],
      distance: 2.5,
      isOnline: true,
      lastSeen: DateTime.now().subtract(Duration(minutes: 15)),
      isVerified: true,
      location: 'London, UK',
      tags: ['Wanderlust', 'Tech Savvy', 'Entrepreneur', 'Mindful'],
      profession: 'Content Creator',
      company: 'Self-Employed',
      education: 'Journalism Major',
      isFavourite: false,
      isBlocked: false,
      flashConnectPreferences: FlashConnectPreferences(
        meetingTime: 'Afternoon',
        dateType: 'Coffee Chat',
        selectedInterest: 'Technology',
        ageRange: '23-28',
        publicPlacePreference: true,
        distancePreference: 3.0,
      ),
      latitude: 51.5074,
      longitude: -0.1278,
    ),
    UserProfile(
      id: '3',
      name: 'Alex',
      age: 26,
      bio: 'Software engineer by day, rock climber by weekend 🧗‍♂️ Love coding, craft beer, and outdoor adventures. Always looking for new climbing partners!',
      photos: ['https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80'],
      interests: ['Rock Climbing', 'Coding', 'Gaming', 'Craft Beer', 'Hiking', 'Camping', 'Technology'],
      distance: 0.8,
      isOnline: false,
      lastSeen: DateTime.now().subtract(Duration(hours: 2)),
      isVerified: false,
      location: 'San Francisco',
      tags: ['Adventurous', 'Tech Enthusiast', 'Outdoorsy', 'Active'],
      profession: 'Software Engineer',
      company: 'Tech Startup',
      education: 'Computer Science',
      isFavourite: false,
      isBlocked: false,
      flashConnectPreferences: FlashConnectPreferences(
        meetingTime: 'Weekend',
        dateType: 'Activity/Sports',
        selectedInterest: 'Sports & Fitness',
        ageRange: '24-30',
        publicPlacePreference: true,
        distancePreference: 2.0,
      ),
      latitude: 37.7749,
      longitude: -122.4194,
    ),
    UserProfile(
      id: '4',
      name: 'Jessica',
      age: 25,
      bio: 'Book lover and coffee enthusiast 📚☕ Working as a writer and always looking for inspiration. Love deep conversations and quiet cafes.',
      photos: ['https://images.unsplash.com/photo-1544005313-94ddf0286df2?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80'],
      interests: ['Reading', 'Coffee', 'Yoga', 'Writing', 'Museums', 'Poetry', 'Film'],
      distance: 0.5,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: true,
      location: 'Nearby Cafe',
      tags: ['Bookworm', 'Writer', 'Coffee Lover', 'Creative'],
      profession: 'Writer',
      company: 'Freelance',
      education: 'Literature',
      isFavourite: false,
      isBlocked: false,
      flashConnectPreferences: FlashConnectPreferences(
        meetingTime: 'Morning',
        dateType: 'Coffee Chat',
        selectedInterest: 'Coffee & Tea',
        ageRange: '24-30',
        publicPlacePreference: true,
        distancePreference: 2.0,
      ),
      latitude: 40.7130,
      longitude: -74.0050,
    ),
    UserProfile(
      id: '5',
      name: 'Michael',
      age: 28,
      bio: 'Musician and foodie 🎵🍜 Playing guitar in local bands and exploring all the best restaurants in town. Love live music and trying new cuisines.',
      photos: ['https://images.unsplash.com/photo-1504593811423-6dd665756598?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80'],
      interests: ['Music', 'Guitar', 'Food', 'Concerts', 'Cooking', 'Wine', 'Travel'],
      distance: 3.2,
      isOnline: true,
      lastSeen: DateTime.now().subtract(Duration(minutes: 5)),
      isVerified: true,
      location: 'Chicago',
      tags: ['Musician', 'Foodie', 'Creative', 'Social'],
      profession: 'Musician',
      company: 'Local Bands',
      education: 'Music School',
      isFavourite: false,
      isBlocked: false,
      flashConnectPreferences: FlashConnectPreferences(
        meetingTime: 'Evening',
        dateType: 'Food & Drinks',
        selectedInterest: 'Food & Dining',
        ageRange: '25-32',
        publicPlacePreference: true,
        distancePreference: 4.0,
      ),
      latitude: 41.8781,
      longitude: -87.6298,
    ),
    UserProfile(
      id: '6',
      name: 'Sophia',
      age: 22,
      bio: 'Art student with a passion for painting and sustainability 🎨🌿 Working on eco-friendly art projects and exploring sustainable living.',
      photos: ['https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80'],
      interests: ['Painting', 'Sustainability', 'Art', 'Gardening', 'Yoga', 'Meditation', 'Nature'],
      distance: 1.8,
      isOnline: false,
      lastSeen: DateTime.now().subtract(Duration(hours: 1)),
      isVerified: false,
      location: 'Portland',
      tags: ['Artist', 'Eco-Friendly', 'Creative', 'Mindful'],
      profession: 'Art Student',
      company: 'University',
      education: 'Fine Arts',
      isFavourite: false,
      isBlocked: false,
      flashConnectPreferences: FlashConnectPreferences(
        meetingTime: 'Afternoon',
        dateType: 'Arts & Culture',
        selectedInterest: 'Art & Design',
        ageRange: '21-28',
        publicPlacePreference: true,
        distancePreference: 3.0,
      ),
      latitude: 45.5152,
      longitude: -122.6784,
    ),
    UserProfile(
      id: '7',
      name: 'David',
      age: 30,
      bio: 'Entrepreneur and fitness enthusiast 🏋️‍♂️💼 Building a health tech startup while maintaining an active lifestyle. Love networking and business talks.',
      photos: ['https://images.unsplash.com/photo-1500648767791-00dcc994a43e?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80'],
      interests: ['Fitness', 'Entrepreneurship', 'Technology', 'Networking', 'Reading', 'Travel', 'Investing'],
      distance: 4.5,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: true,
      location: 'Austin',
      tags: ['Entrepreneur', 'Fitness', 'Business', 'Ambitious'],
      profession: 'Startup Founder',
      company: 'Health Tech Startup',
      education: 'MBA',
      isFavourite: false,
      isBlocked: false,
      flashConnectPreferences: FlashConnectPreferences(
        meetingTime: 'Lunch',
        dateType: 'Business Networking',
        selectedInterest: 'Business & Finance',
        ageRange: '28-35',
        publicPlacePreference: true,
        distancePreference: 5.0,
      ),
      latitude: 30.2672,
      longitude: -97.7431,
    ),
    UserProfile(
      id: '8',
      name: 'Olivia',
      age: 27,
      bio: 'Doctor with a passion for helping others and traveling the world 🩺✈️ Love learning about different cultures and trying new foods.',
      photos: ['https://images.unsplash.com/photo-1534528741775-53994a69daeb?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80'],
      interests: ['Medicine', 'Travel', 'Food', 'Languages', 'Dancing', 'Volunteering', 'Photography'],
      distance: 2.2,
      isOnline: false,
      lastSeen: DateTime.now().subtract(Duration(hours: 3)),
      isVerified: true,
      location: 'Boston',
      tags: ['Doctor', 'Compassionate', 'Traveler', 'Adventurous'],
      profession: 'Medical Doctor',
      company: 'Hospital',
      education: 'Medical School',
      isFavourite: false,
      isBlocked: false,
      flashConnectPreferences: FlashConnectPreferences(
        meetingTime: 'Evening',
        dateType: 'Food & Drinks',
        selectedInterest: 'Travel & Adventure',
        ageRange: '25-32',
        publicPlacePreference: true,
        distancePreference: 3.0,
      ),
      latitude: 42.3601,
      longitude: -71.0589,
    ),
    UserProfile(
      id: '9',
      name: 'James',
      age: 29,
      bio: 'Chef and food blogger passionate about creating amazing culinary experiences 👨‍🍳📸 Love teaching cooking classes and discovering hidden food gems.',
      photos: ['https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80'],
      interests: ['Cooking', 'Food', 'Blogging', 'Wine', 'Travel', 'Photography', 'Teaching'],
      distance: 1.5,
      isOnline: true,
      lastSeen: DateTime.now().subtract(Duration(minutes: 10)),
      isVerified: true,
      location: 'New Orleans',
      tags: ['Chef', 'Food Expert', 'Creative', 'Passionate'],
      profession: 'Executive Chef',
      company: 'Restaurant Group',
      education: 'Culinary School',
      isFavourite: false,
      isBlocked: false,
      flashConnectPreferences: FlashConnectPreferences(
        meetingTime: 'Dinner',
        dateType: 'Food & Drinks',
        selectedInterest: 'Food & Dining',
        ageRange: '27-35',
        publicPlacePreference: true,
        distancePreference: 2.5,
      ),
      latitude: 29.9511,
      longitude: -90.0715,
    ),
    UserProfile(
      id: '10',
      name: 'Isabella',
      age: 26,
      bio: 'Fashion designer and yoga instructor 👗🧘‍♀️ Creating sustainable fashion while maintaining a mindful lifestyle. Love mixing creativity with wellness.',
      photos: ['https://images.unsplash.com/photo-1517841905240-472988babdf9?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80'],
      interests: ['Fashion', 'Yoga', 'Sustainability', 'Design', 'Meditation', 'Wellness', 'Art'],
      distance: 0.9,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: true,
      location: 'Los Angeles',
      tags: ['Fashion Designer', 'Yogi', 'Eco-Conscious', 'Creative'],
      profession: 'Fashion Designer',
      company: 'Sustainable Fashion Brand',
      education: 'Fashion Institute',
      isFavourite: false,
      isBlocked: false,
      flashConnectPreferences: FlashConnectPreferences(
        meetingTime: 'Morning',
        dateType: 'Wellness Activity',
        selectedInterest: 'Wellness & Self-Care',
        ageRange: '24-30',
        publicPlacePreference: true,
        distancePreference: 2.0,
      ),
      latitude: 34.0522,
      longitude: -118.2437,
    ),
  ];

  ColorTheme get _currentTheme => _colorThemes[_currentIndex % _colorThemes.length];

  @override
  void initState() {
    super.initState();
    _reactionController.addListener(_onReactionTextChanged);
    _initializeLocation();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _reactionController.dispose();
    _reactionFocusNode.dispose();
    _locationSubscription?.cancel();
    super.dispose();
  }

  void _initializeLocation() {
    try {
      _locationSubscription = LocationService.getPositionStream().listen(
            (position) {
          final currentLocation = LatLng(position.latitude, position.longitude);
          ref.read(currentLocationProvider.notifier).state = currentLocation;
        },
        onError: (error) {
          print('Location stream error: $error');
        },
        cancelOnError: true,
      );
    } catch (e) {
      print('Error initializing location: $e');
    }
  }

  // Handle back button for swipe page
  Future<bool> _onSwipePageBack() async {
    // If Flash Connect is showing, go back to swipe page
    if (_showFlashConnect) {
      setState(() => _showFlashConnect = false);
      return false;
    }

    // If image is fullscreen, hide it
    if (_showImageFullscreen) {
      _hideFullscreenImage();
      return false;
    }

    // If reaction input is showing, hide it
    if (_showReactionInput) {
      setState(() {
        _showReactionInput = false;
        _showEmojiPicker = false;
        _reactionController.clear();
        _reactionFocusNode.unfocus();
      });
      return false;
    }

    // Double back to exit for swipe page
    final now = DateTime.now();
    if (_currentBackPressTime == null ||
        now.difference(_currentBackPressTime!) > const Duration(seconds: 2)) {
      _currentBackPressTime = now;

      // Show exit prompt
      setState(() => _showExitPrompt = true);

      // Hide exit prompt after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => _showExitPrompt = false);
        }
      });

      return false;
    }

    // Exit the app
    return true;
  }

  // Flash Connect method with proper location checking
  Future<void> _onFlashConnectPressed() async {
    if (_isLocationChecking) return;

    setState(() {
      _isLocationChecking = true;
    });

    try {
      final locationStatus = await LocationService.checkLocationStatus();
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();

      if (locationStatus == LocationStatus.enabled && isServiceEnabled) {
        final position = await LocationService.getCurrentPosition();
        if (position != null) {
          final location = LatLng(position.latitude, position.longitude);
          ref.read(currentLocationProvider.notifier).state = location;
          setState(() => _showFlashConnect = true);
        } else {
          _showLocationRequiredDialog();
        }
      } else {
        _showLocationRequiredDialog();
      }
    } catch (e) {
      print('Error in Flash Connect: $e');
      _showLocationRequiredDialog();
    } finally {
      setState(() {
        _isLocationChecking = false;
      });
    }
  }

  void _showLocationRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Location Required'),
        content: Text('Flash Connect needs location access to show nearby users.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              LocationService.openLocationSettings();
            },
            child: Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _navigateToUserProfilePage(UserProfile profile) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserProfilePage(
          user: profile,
          isFromLikedYouTab: false,
        ),
      ),
    );
  }

  void _onReactionTextChanged() {
    setState(() {});
  }

  void _navigateToProfilePage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProfilePage(),
      ),
    );
  }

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
          _resetCardPosition();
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
          _resetCardPosition();
        });
      });
    }
  }

  void _resetCardPosition() {
    _position = Offset.zero;
    _angle = 0.0;
    _scale = 1.0;
    _isSwiping = false;
    _showReactionInput = false;
    _showEmojiPicker = false;
    _reactionController.clear();
  }

  Future<void> _animateSwipe(double targetX) async {
    final duration = const Duration(milliseconds: 400);
    const curve = Curves.easeInOut;

    final controller = AnimationController(duration: duration, vsync: this);
    final animation = CurvedAnimation(parent: controller, curve: curve);

    final startX = _position.dx;
    final startAngle = _angle;
    final startScale = _scale;

    animation.addListener(() {
      setState(() {
        final progress = animation.value;
        _position = Offset(startX + (targetX - startX) * progress, -progress * 50);
        _angle = startAngle + (targetX.sign * 0.1 - startAngle) * progress;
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
      _angle = _position.dx * 0.002;
      _scale = 1.0 - (_position.dx.abs() / MediaQuery.of(context).size.width) * 0.1;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isSwiping) return;

    const double swipeThreshold = 80.0;

    if (_position.dx.abs() > swipeThreshold) {
      if (_position.dx > 0) {
        _handleLike();
      } else {
        _swipeLeft();
      }
    } else {
      _resetToCenter();
    }
  }

  void _resetToCenter() {
    final controller = AnimationController(
      duration: const Duration(milliseconds: 300),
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
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _sendMessage(UserProfile user) {
    try {
      final connectedUsersNotifier = ref.read(connectedUsersProvider.notifier);
      connectedUsersNotifier.addUser(user);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ChatScreen(user: user),
        ),
      ).then((_) {
        if (_currentIndex < _profiles.length - 1) {
          setState(() {
            _currentIndex++;
            _showReactionInput = false;
            _showEmojiPicker = false;
            _reactionController.clear();
          });
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // REACTION METHODS
  // REACTION METHODS - UPDATED VERSION
  void _toggleReactionInput() {
    setState(() {
      _showReactionInput = !_showReactionInput;
      _showEmojiPicker = false;
      if (_showReactionInput) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_reactionFocusNode.hasFocus) {
            _reactionFocusNode.unfocus();
          }
          _reactionFocusNode.requestFocus();
        });
      } else {
        _reactionController.clear();
        _reactionFocusNode.unfocus();
      }
    });
  }

  void _toggleEmojiPicker() {
    setState(() {
      _showEmojiPicker = !_showEmojiPicker;
      if (_showEmojiPicker) {
        _reactionFocusNode.unfocus();
      } else {
        Future.delayed(const Duration(milliseconds: 100), () {
          _reactionFocusNode.requestFocus();
        });
      }
    });
  }

  void _insertEmoji(String emoji) {
    // Set the emoji as the reaction text
    _reactionController.text = emoji;

    // Automatically send the reaction after a short delay
    Future.delayed(const Duration(milliseconds: 300), () {
      _sendTextReaction();
    });
  }

  void _sendTextReaction() {
    final reaction = _reactionController.text.trim();
    if (reaction.isNotEmpty) {
      _sendReaction(reaction);
    }
  }

  void _sendReaction(String reaction) {
    final currentProfile = _profiles[_currentIndex];
    print('Reaction sent: "$reaction" to ${currentProfile.name}');

    setState(() {
      _showReactionInput = false;
      _showEmojiPicker = false;
      _reactionController.clear();
      _reactionFocusNode.unfocus();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              'Reaction "$reaction" sent to ${currentProfile.name}! 🎉',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );

    if (_currentIndex < _profiles.length - 1) {
      Future.delayed(const Duration(milliseconds: 500), () {
        setState(() {
          _currentIndex++;
        });
      });
    }
  }

  Widget _buildReactionInputOverlay() {
    final isDarkMode = ref.watch(isDarkModeProvider);
    final hasText = _reactionController.text.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[900] : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // Emoji Button
                GestureDetector(
                  onTap: _toggleEmojiPicker,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _showEmojiPicker ? _currentTheme.primary.withOpacity(0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Icon(
                      _showEmojiPicker ? Icons.emoji_emotions : Icons.emoji_emotions_outlined,
                      color: _showEmojiPicker ? _currentTheme.primary : Colors.grey.shade600,
                      size: 22,
                    ),
                  ),
                ),

                // Text Field
                Expanded(
                  child: TextField(
                    controller: _reactionController,
                    focusNode: _reactionFocusNode,
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Type your reaction...',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 15,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    maxLines: 1,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendTextReaction(),
                    keyboardType: TextInputType.text,
                  ),
                ),

                // Send Button
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: hasText
                        ? LinearGradient(
                      colors: [_currentTheme.primary, _currentTheme.secondary],
                    )
                        : null,
                    color: hasText ? null : Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: hasText ? _sendTextReaction : null,
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        width: 40,
                        height: 40,
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          Icons.send_rounded,
                          color: hasText ? Colors.white : Colors.grey.shade500,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),

                // Close Button
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showReactionInput = false;
                      _showEmojiPicker = false;
                      _reactionController.clear();
                      _reactionFocusNode.unfocus();
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: isDarkMode ? Colors.white : Colors.black87,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),

            // Emoji Picker (if shown)
            if (_showEmojiPicker)
              Container(
                margin: const EdgeInsets.only(top: 12),
                child: _buildEmojiPicker(isDarkMode),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmojiPicker(bool isDarkMode) {
    final popularEmojis = [
      '😀', '😍', '😂', '🥰', '😎', '🤩', '😊', '🙂',
      '❤️', '👍', '👏', '🎉', '🔥', '⭐', '🌟', '💫',
      '💖', '💕', '💯', '😅', '🤣', '😭', '😡', '🥺'
    ];

    return Material(
      color: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[900] : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 3),
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.emoji_emotions,
                    color: _currentTheme.primary, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Quick Reactions',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _toggleEmojiPicker,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: isDarkMode ? Colors.white : Colors.black87,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: popularEmojis.map((emoji) {
                return GestureDetector(
                  onTap: () {
                    _insertEmoji(emoji); // This will now automatically send the emoji
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
                      ),
                    ),
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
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

  Future<void> _refreshLocation() async {
    try {
      final locationStatus = await LocationService.checkLocationStatus();
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();

      if (locationStatus == LocationStatus.enabled && isServiceEnabled) {
        final position = await LocationService.getCurrentPosition();
        if (position != null) {
          final location = LatLng(position.latitude, position.longitude);
          ref.read(currentLocationProvider.notifier).state = location;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Location updated! Found ${_profiles.length} users'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          if (_showFlashConnect) {
            setState(() {});
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location unavailable. Please enable location services.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error refreshing location: $e');
    }
  }

  List<UserProfile> _getNearbyProfiles(LatLng? currentLocation) {
    if (currentLocation == null) return _profiles;

    return _profiles.map((profile) {
      if (profile.latitude != null && profile.longitude != null) {
        final distance = LocationService.calculateDistance(
            currentLocation,
            LatLng(profile.latitude!, profile.longitude!)
        );
        return profile.copyWith(distance: distance);
      }
      return profile;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(isDarkModeProvider);
    final currentLocation = ref.read(currentLocationProvider);

    if (_showImageFullscreen && _fullscreenImageUrl != null) {
      return _buildFullscreenImage();
    }

    if (_showFlashConnect) {
      return _buildFlashConnectPage(isDarkMode, currentLocation);
    }

    // SWIPE PAGE with double back to exit
    return WillPopScope(
      onWillPop: _onSwipePageBack,
      child: Stack(
        children: [
          _buildSwipePage(isDarkMode),

          // Exit prompt overlay
          if (_showExitPrompt)
            Positioned(
              bottom: 100,
              left: 0,
              right: 0,
              child: _buildExitPrompt(isDarkMode),
            ),
        ],
      ),
    );
  }

  Widget _buildExitPrompt(bool isDarkMode) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[800]!.withOpacity(0.9) : Colors.black.withOpacity(0.8),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.exit_to_app,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              'Press back again to exit',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlashConnectPage(bool isDarkMode, LatLng? currentLocation) {
    if (currentLocation == null) {
      return _buildLocationUnavailableState(isDarkMode);
    }

    final nearbyProfiles = _getNearbyProfiles(currentLocation);

    // FLASH CONNECT PAGE - back goes to swipe page
    return WillPopScope(
      onWillPop: () async {
        setState(() => _showFlashConnect = false);
        return false;
      },
      child: Scaffold(
        backgroundColor: isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: isDarkMode ? Colors.white : Colors.black87),
            onPressed: () => setState(() => _showFlashConnect = false),
          ),
          title: Row(
            children: [
              const SizedBox(width: 6),
              Text(
                'Near By',
                style: TextStyle(
                    color: _currentTheme.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold
                ),
              ),
            ],
          ),
          actions: [
            _ThemeToggleButton(isDarkMode: isDarkMode, onToggle: _toggleTheme),
            IconButton(
              icon: Icon(Icons.edit, color: _currentTheme.primary),
              onPressed: _openFlashConnectSettings,
              tooltip: 'Edit Preferences',
            ),
            IconButton(
              icon: Icon(Icons.refresh, color: _currentTheme.primary),
              onPressed: _refreshLocation,
              tooltip: 'Refresh',
            ),
          ],
        ),
        body: nearbyProfiles.isEmpty
            ? _buildEmptyState(isDarkMode)
            : _buildFlashConnectContent(isDarkMode, nearbyProfiles, currentLocation),
      ),
    );
  }

  Widget _buildFullscreenImage() {
    // FULLSCREEN IMAGE - back goes to swipe page
    return WillPopScope(
      onWillPop: () async {
        _hideFullscreenImage();
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            GestureDetector(
              onTap: _hideFullscreenImage,
              child: Center(
                child: Image.network(
                  _fullscreenImageUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Center(child: Icon(Icons.error, color: Colors.white, size: 50)),
                ),
              ),
            ),
            Positioned(
              top: 50,
              right: 20,
              child: IconButton(
                icon: Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: _hideFullscreenImage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwipePage(bool isDarkMode) {
    final currentProfile = _profiles[_currentIndex];

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _currentTheme.gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.bolt,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'CHATTRIX',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: _currentTheme.primary,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'connect • chat • meet',
                  style: TextStyle(
                    fontSize: 8,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const Spacer(),
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _currentTheme.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.flash_on,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              onPressed: _isLocationChecking ? null : _onFlashConnectPressed,
              tooltip: 'Flash Connect',
            ),
          ],
        ),
        actions: [
          _ThemeToggleButton(isDarkMode: isDarkMode, onToggle: _toggleTheme),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _currentTheme.primary.withOpacity(0.3)),
              ),
              child: Icon(
                Icons.person,
                color: _currentTheme.primary,
                size: 20,
              ),
            ),
            onPressed: _navigateToProfilePage,
            tooltip: 'My Profile',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background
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

          // Next profile preview
          if (_currentIndex < _profiles.length - 1)
            Center(
              child: Opacity(
                opacity: 0.2,
                child: Transform.scale(
                  scale: 0.85,
                  child: _ProfileCard(
                    profile: _profiles[_currentIndex + 1],
                    isDarkMode: isDarkMode,
                    colorTheme: _colorThemes[(_currentIndex + 1) % _colorThemes.length],
                    onImageTap: _showFullscreenImage,
                    onDetailsExpanded: (_) {},
                  ),
                ),
              ),
            ),

          // Current profile card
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
                      profile: _profiles[_currentIndex],
                      isDarkMode: isDarkMode,
                      colorTheme: _currentTheme,
                      onImageTap: _showFullscreenImage,
                      onDetailsExpanded: _onDetailsExpanded,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Swipe indicator
          if (_position.dx.abs() > 10 && !_isSwiping)
            Positioned(
              top: MediaQuery.of(context).size.height * 0.4,
              left: _position.dx > 0 ? 40 : null,
              right: _position.dx < 0 ? 40 : null,
              child: AnimatedOpacity(
                opacity: (_position.dx.abs() / 200).clamp(0.0, 1.0),
                duration: const Duration(milliseconds: 150),
                child: _SwipeIndicator(isLike: _position.dx > 0, colorTheme: _currentTheme),
              ),
            ),

          // Reaction Input Overlay
          if (_showReactionInput)
            Positioned(
              top: 80,
              left: 20,
              right: 20,
              child: _buildReactionInputOverlay(),
            ),

          // Bottom action buttons
          if (_showActionButtons)
            Positioned(
              bottom: 15,
              left: 0,
              right: 0,
              child: _BottomActionButtons(
                onCancel: _isSwiping ? null : _swipeLeft,
                onLike: _isSwiping ? null : _handleLike,
                onMessage: _isSwiping ? null : () => _sendMessage(_profiles[_currentIndex]),
                onReaction: _isSwiping ? null : _toggleReactionInput,
                isSwiping: _isSwiping,
                colorTheme: _currentTheme,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFlashConnectContent(bool isDarkMode, List<UserProfile> nearbyProfiles, LatLng? currentLocation) {
    return Column(
      children: [
        // Location info header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.grey[900] : Colors.grey[100],
            border: Border(
              bottom: BorderSide(color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.location_on, size: 16, color: _currentTheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Showing ${nearbyProfiles.length} users near your location',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white70 : Colors.grey[700],
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                '${nearbyProfiles.length} people',
                style: TextStyle(
                  color: _currentTheme.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        // Profiles list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: nearbyProfiles.length,
            itemBuilder: (context, index) {
              final profile = nearbyProfiles[index];
              final cardTheme = _colorThemes[index % _colorThemes.length];
              return _FlashConnectProfileCard(
                profile: profile,
                isDarkMode: isDarkMode,
                colorTheme: cardTheme,
                onTap: () => _navigateToUserProfilePage(profile),
                onConnect: () => _sendMessage(profile),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLocationUnavailableState(bool isDarkMode) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 80, color: isDarkMode ? Colors.grey[600] : Colors.grey[400]),
            const SizedBox(height: 20),
            Text('Location Required', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('Enable location to use Flash Connect', style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600], fontSize: 14), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => setState(() => _showFlashConnect = false),
              style: ElevatedButton.styleFrom(
                backgroundColor: _currentTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.group, size: 80, color: isDarkMode ? Colors.grey[600] : Colors.grey[400]),
            const SizedBox(height: 20),
            Text('No users found', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('Try refreshing location or check back later', style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600], fontSize: 14), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _refreshLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: _currentTheme.primary,
                foregroundColor: Colors.white,
              ),
              child: Text('Refresh Location'),
            ),
          ],
        ),
      ),
    );
  }

  void _onDetailsExpanded(bool isExpanded) {
    setState(() {
      _showActionButtons = !isExpanded;
    });
  }

  void _openFlashConnectSettings() {
    final isDarkMode = ref.read(isDarkModeProvider);
    final userPreferences = ref.read(userFlashConnectPreferencesProvider);

    showDialog(
      context: context,
      builder: (context) {
        FlashConnectPreferences tempPreferences = userPreferences;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.9,
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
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
                            color: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.flash_on, color: _currentTheme.secondary, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Flash Connect Preferences',
                              style: TextStyle(
                                color: isDarkMode ? Colors.white : Colors.black87,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: isDarkMode ? Colors.white70 : Colors.grey[700]),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),

                    // Content
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Current Settings
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDarkMode ? Colors.grey[900]!.withOpacity(0.3) : Colors.blue[50],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDarkMode ? Colors.grey[700]! : Colors.blue[100]!,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.settings, color: _currentTheme.primary, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Current Preferences',
                                        style: TextStyle(
                                          color: isDarkMode ? Colors.white : Colors.black87,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  _buildPreferenceRow('Meeting Time', tempPreferences.meetingTime),
                                  _buildPreferenceRow('Date Type', tempPreferences.dateType),
                                  _buildPreferenceRow('Interest', tempPreferences.selectedInterest),
                                  _buildPreferenceRow('Age Range', tempPreferences.ageRange),
                                  _buildPreferenceRow('Max Distance', '${tempPreferences.distancePreference.toInt()} km'),
                                  _buildPreferenceRow('Public Places', tempPreferences.publicPlacePreference ? 'Yes' : 'No'),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Meeting Time
                            _buildPreferenceSection(
                              '🕐 Preferred Meeting Time',
                              [
                                'Any Time',
                                'Morning (6AM-12PM)',
                                'Lunch Time (12PM-2PM)',
                                'Afternoon (2PM-6PM)',
                                'Evening (6PM-10PM)',
                                'Night (10PM+)',
                                'Weekend'
                              ],
                              tempPreferences.meetingTime,
                                  (value) {
                                setDialogState(() {
                                  tempPreferences = tempPreferences.copyWith(meetingTime: value);
                                });
                              },
                              isDarkMode,
                            ),
                            const SizedBox(height: 20),

                            // Date Type
                            _buildPreferenceSection(
                              '💝 Date Type',
                              [
                                'Coffee Chat',
                                'Dinner',
                                'Walk in Park',
                                'Movie',
                                'Casual Lunch',
                                'Activity/Sports',
                                'Drinks',
                                'Networking'
                              ],
                              tempPreferences.dateType,
                                  (value) {
                                setDialogState(() {
                                  tempPreferences = tempPreferences.copyWith(dateType: value);
                                });
                              },
                              isDarkMode,
                            ),
                            const SizedBox(height: 20),

                            // Interest
                            _buildPreferenceSection(
                              '🎯 Main Interest',
                              [
                                'All Interests',
                                'Coffee & Tea',
                                'Hiking & Outdoors',
                                'Art & Museums',
                                'Sports & Fitness',
                                'Music & Concerts',
                                'Technology',
                                'Books & Reading'
                              ],
                              tempPreferences.selectedInterest,
                                  (value) {
                                setDialogState(() {
                                  tempPreferences = tempPreferences.copyWith(selectedInterest: value);
                                });
                              },
                              isDarkMode,
                            ),
                            const SizedBox(height: 20),

                            // Age Range
                            _buildPreferenceSection(
                              '👥 Age Range',
                              [
                                '18-22',
                                '21-25',
                                '23-30',
                                '28-35',
                                '33-40',
                                '38-45',
                                '40+'
                              ],
                              tempPreferences.ageRange,
                                  (value) {
                                setDialogState(() {
                                  tempPreferences = tempPreferences.copyWith(ageRange: value);
                                });
                              },
                              isDarkMode,
                            ),
                            const SizedBox(height: 20),

                            // Distance
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDarkMode ? Colors.grey[800]!.withOpacity(0.3) : Colors.grey[50],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.location_on, color: _currentTheme.secondary, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Maximum Distance',
                                        style: TextStyle(
                                          color: isDarkMode ? Colors.white : Colors.black87,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Within ${tempPreferences.distancePreference.toInt()} kilometers',
                                    style: TextStyle(
                                      color: isDarkMode ? Colors.white70 : Colors.grey[700],
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Slider(
                                    value: tempPreferences.distancePreference,
                                    min: 1,
                                    max: 50,
                                    divisions: 49,
                                    onChanged: (value) {
                                      setDialogState(() {
                                        tempPreferences = tempPreferences.copyWith(distancePreference: value);
                                      });
                                    },
                                    activeColor: _currentTheme.secondary,
                                    inactiveColor: isDarkMode ? Colors.grey[600] : Colors.grey[300],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('1km', style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey[600])),
                                      Text('50km', style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey[600])),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Public Places
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDarkMode ? Colors.grey[800]!.withOpacity(0.3) : Colors.grey[50],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.security, color: _currentTheme.secondary, size: 24),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Public Places Only',
                                          style: TextStyle(
                                            color: isDarkMode ? Colors.white : Colors.black87,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'For safety and comfort',
                                          style: TextStyle(
                                            color: isDarkMode ? Colors.white60 : Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch(
                                    value: tempPreferences.publicPlacePreference,
                                    onChanged: (value) {
                                      setDialogState(() {
                                        tempPreferences = tempPreferences.copyWith(publicPlacePreference: value);
                                      });
                                    },
                                    activeColor: _currentTheme.secondary,
                                    activeTrackColor: _currentTheme.secondary.withOpacity(0.3),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Save Button
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                ref.read(userFlashConnectPreferencesProvider.notifier).state = tempPreferences;
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Preferences saved successfully!'),
                                    backgroundColor: Colors.green,
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _currentTheme.secondary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: Text('Save Preferences', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPreferenceRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceSection(String title, List<String> options, String selectedValue,
      Function(String) onChanged, bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) => GestureDetector(
            onTap: () => onChanged(option),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: selectedValue == option
                    ? _currentTheme.secondary
                    : (isDarkMode ? Colors.grey[800]! : Colors.grey[100]!),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selectedValue == option
                      ? _currentTheme.secondary
                      : (isDarkMode ? Colors.grey[600]! : Colors.grey[400]!),
                ),
              ),
              child: Text(
                option,
                style: TextStyle(
                  color: selectedValue == option
                      ? Colors.white
                      : (isDarkMode ? Colors.white70 : Colors.black87),
                  fontWeight: selectedValue == option ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
            ),
          )).toList(),
        ),
      ],
    );
  }
}

class ColorTheme {
  final Color primary;
  final Color secondary;
  final List<Color> gradient;

  ColorTheme({
    required this.primary,
    required this.secondary,
    required this.gradient,
  });
}

class _ThemeToggleButton extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onToggle;

  const _ThemeToggleButton({
    required this.isDarkMode,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        isDarkMode ? Icons.light_mode : Icons.dark_mode,
        color: isDarkMode ? Colors.amber : Colors.grey[700],
      ),
      onPressed: onToggle,
    );
  }
}

class _ProfileCard extends StatefulWidget {
  final UserProfile profile;
  final bool isDarkMode;
  final ColorTheme colorTheme;
  final Function(String) onImageTap;
  final Function(bool) onDetailsExpanded;

  const _ProfileCard({
    required this.profile,
    required this.isDarkMode,
    required this.colorTheme,
    required this.onImageTap,
    required this.onDetailsExpanded,
  });

  @override
  State<_ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends State<_ProfileCard> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  bool _showUserInfoInScroll = false;
  bool _showAboutSection = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final offset = _scrollController.offset;

    setState(() {
      _scrollOffset = offset;
      _showUserInfoInScroll = offset > 50;
      _showAboutSection = offset > 100;
    });

    widget.onDetailsExpanded(offset > 50);
  }

  Widget _buildProfileImage() {
    final imageUrl = widget.profile.photos.isNotEmpty
        ? widget.profile.photos.first
        : 'https://via.placeholder.com/400x600/CCCCCC/969696?text=No+Image';

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
      },
      errorBuilder: (context, error, stackTrace) {
        print('Image load error: $error');
        return _buildErrorPlaceholder(widget.isDarkMode);
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildLoadingPlaceholder(widget.isDarkMode);
      },
    );
  }

  Widget _buildErrorPlaceholder(bool isDarkMode) {
    return Container(
      color: isDarkMode ? const Color(0xFF2D2D2D) : const Color(0xFFE9ECEF),
      child: Center(
        child: Icon(
          Icons.person,
          size: 80,
          color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder(bool isDarkMode) {
    return Container(
      color: isDarkMode ? const Color(0xFF2D2D2D) : const Color(0xFFE9ECEF),
      child: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(widget.colorTheme.primary),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      child: Stack(
        children: [
          GestureDetector(
            onTap: () => widget.onImageTap(widget.profile.photos.first),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              child: _buildProfileImage(),
            ),
          ),

          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  widget.colorTheme.primary.withOpacity(0.1),
                  widget.colorTheme.primary.withOpacity(0.3),
                  widget.colorTheme.primary.withOpacity(0.8),
                ],
                stops: [0.0, 0.3, 0.6, 1.0],
              ),
            ),
          ),

          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: _showUserInfoInScroll ? 0.0 : 1.0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${widget.profile.name}, ${widget.profile.age}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(blurRadius: 10, color: Colors.black),
                                        Shadow(blurRadius: 20, color: Colors.black),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (widget.profile.isVerified)
                                    Icon(Icons.verified, color: Colors.blue[300], size: 24),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.profile.location ?? 'Location not set',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 18,
                                  shadows: const [
                                    Shadow(blurRadius: 5, color: Colors.black),
                                    Shadow(blurRadius: 10, color: Colors.black),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned.fill(
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const ClampingScrollPhysics(),
              child: Column(
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.6,
                  ),

                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          widget.colorTheme.primary.withOpacity(0.1),
                          widget.colorTheme.primary.withOpacity(0.3),
                          widget.colorTheme.primary.withOpacity(0.95),
                        ],
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      children: [
                        if (_showUserInfoInScroll)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                '${widget.profile.name}, ${widget.profile.age}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 32,
                                                  fontWeight: FontWeight.bold,
                                                  shadows: [
                                                    Shadow(blurRadius: 10, color: Colors.black),
                                                    Shadow(blurRadius: 20, color: Colors.black),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              if (widget.profile.isVerified)
                                                Icon(Icons.verified, color: Colors.blue[300], size: 24),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            widget.profile.location ?? 'Location not set',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.9),
                                              fontSize: 18,
                                              shadows: const [
                                                Shadow(blurRadius: 5, color: Colors.black),
                                                Shadow(blurRadius: 10, color: Colors.black),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                        if (_showAboutSection)
                          _buildDetailedInfoSection(),

                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.5,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedInfoSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.profile.bio != null && widget.profile.bio!.isNotEmpty) ...[
            Text(
              'About',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.profile.bio!,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 16,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
          ],

          if (widget.profile.interests.isNotEmpty) ...[
            Text(
              'Interests',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: widget.profile.interests.map((interest) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: widget.colorTheme.secondary.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: widget.colorTheme.secondary.withOpacity(0.6),
                    width: 1,
                  ),
                ),
                child: Text(
                  interest,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 30),
          ],

          if ((widget.profile.profession != null && widget.profile.profession!.isNotEmpty) ||
              (widget.profile.education != null && widget.profile.education!.isNotEmpty)) ...[
            Text(
              'Career & Education',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (widget.profile.profession != null && widget.profile.profession!.isNotEmpty)
              _buildDetailRow(Icons.work, 'Profession', widget.profile.profession!),
            if (widget.profile.company != null && widget.profile.company!.isNotEmpty)
              _buildDetailRow(Icons.business, 'Company', widget.profile.company!),
            if (widget.profile.education != null && widget.profile.education!.isNotEmpty)
              _buildDetailRow(Icons.school, 'Education', widget.profile.education!),
            const SizedBox(height: 30),
          ],

          if (widget.profile.flashConnectPreferences != null) ...[
            Text(
              'Flash Connect Preferences',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  _buildPreferenceDetail('🕐 Meeting Time', widget.profile.flashConnectPreferences!.meetingTime),
                  _buildPreferenceDetail('💝 Date Type', widget.profile.flashConnectPreferences!.dateType),
                  _buildPreferenceDetail('🎯 Interest', widget.profile.flashConnectPreferences!.selectedInterest),
                  _buildPreferenceDetail('👥 Age Range', widget.profile.flashConnectPreferences!.ageRange),
                  _buildPreferenceDetail('📍 Max Distance', '${widget.profile.flashConnectPreferences!.distancePreference.toInt()} km'),
                  _buildPreferenceDetail('🏢 Public Places', widget.profile.flashConnectPreferences!.publicPlacePreference ? 'Yes' : 'No'),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],

          if (widget.profile.tags.isNotEmpty) ...[
            Text(
              'Personality',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: widget.profile.tags.map((tag) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: widget.colorTheme.primary.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: widget.colorTheme.primary.withOpacity(0.6),
                  ),
                ),
                child: Text(
                  tag,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 40),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.8), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceDetail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlashConnectProfileCard extends StatelessWidget {
  final UserProfile profile;
  final bool isDarkMode;
  final ColorTheme colorTheme;
  final VoidCallback onTap;
  final VoidCallback onConnect;

  const _FlashConnectProfileCard({
    required this.profile,
    required this.isDarkMode,
    required this.colorTheme,
    required this.onTap,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    final preferences = profile.flashConnectPreferences;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      elevation: 4,
      shadowColor: isDarkMode ? Colors.black.withOpacity(0.5) : Colors.grey.withOpacity(0.3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          image: DecorationImage(
                            image: NetworkImage(profile.photos.first),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      if (profile.isOnline)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${profile.name}, ${profile.age}',
                              style: TextStyle(
                                color: isDarkMode ? Colors.white : Colors.black87,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (profile.isVerified)
                              Icon(Icons.verified, color: Colors.blue[400], size: 18),
                            const Spacer(),
                            _TrendyConnectButton(
                              onTap: onConnect,
                              colorTheme: colorTheme,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          profile.bio ?? 'No bio available',
                          style: TextStyle(
                            color: isDarkMode ? Colors.white70 : Colors.black54,
                            fontSize: 14,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 14, color: colorTheme.primary),
                            const SizedBox(width: 4),
                            Text(
                              '${profile.distance.toStringAsFixed(1)} km • ${profile.location}',
                              style: TextStyle(
                                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _PreferenceChip(
                    icon: Icons.access_time,
                    text: preferences.meetingTime,
                    isDarkMode: isDarkMode,
                    colorTheme: colorTheme,
                  ),
                  _PreferenceChip(
                    icon: Icons.favorite,
                    text: preferences.dateType,
                    isDarkMode: isDarkMode,
                    colorTheme: colorTheme,
                  ),
                  _PreferenceChip(
                    icon: Icons.tag,
                    text: preferences.selectedInterest,
                    isDarkMode: isDarkMode,
                    colorTheme: colorTheme,
                  ),
                  _PreferenceChip(
                    icon: Icons.person,
                    text: 'Age: ${preferences.ageRange}',
                    isDarkMode: isDarkMode,
                    colorTheme: colorTheme,
                  ),
                  if (preferences.publicPlacePreference)
                    _PreferenceChip(
                      icon: Icons.security,
                      text: 'Public Places Only',
                      isDarkMode: isDarkMode,
                      colorTheme: colorTheme,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrendyConnectButton extends StatelessWidget {
  final VoidCallback onTap;
  final ColorTheme colorTheme;

  const _TrendyConnectButton({
    required this.onTap,
    required this.colorTheme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colorTheme.primary, colorTheme.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colorTheme.primary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bolt,
              color: Colors.white,
              size: 14,
            ),
            const SizedBox(width: 6),
            Text(
              'Connect',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreferenceChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isDarkMode;
  final ColorTheme colorTheme;

  const _PreferenceChip({
    required this.icon,
    required this.text,
    required this.isDarkMode,
    required this.colorTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorTheme.primary.withOpacity(isDarkMode ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorTheme.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colorTheme.primary),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: isDarkMode ? colorTheme.primary.withOpacity(0.9) : colorTheme.primary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomActionButtons extends StatelessWidget {
  final VoidCallback? onCancel;
  final VoidCallback? onLike;
  final VoidCallback? onMessage;
  final VoidCallback? onReaction;
  final bool isSwiping;
  final ColorTheme colorTheme;

  const _BottomActionButtons({
    required this.onCancel,
    required this.onLike,
    required this.onMessage,
    required this.onReaction,
    required this.isSwiping,
    required this.colorTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _ActionButton(
            icon: Icons.close,
            label: '',
            onTap: onCancel,
            isDisabled: isSwiping,
            backgroundColor: Colors.grey.shade700,
            iconColor: Colors.white,
            size: 50,
          ),

          _ActionButton(
            icon: Icons.chat,
            label: '',
            onTap: onMessage,
            isDisabled: isSwiping,
            backgroundColor: Colors.white,
            iconColor: colorTheme.primary,
            size: 50,
          ),

          _ActionButton(
            icon: Icons.add_reaction_outlined,
            label: '',
            onTap: onReaction,
            isDisabled: isSwiping,
            backgroundColor: colorTheme.secondary,
            iconColor: Colors.white,
            size: 50,
          ),

          _ActionButton(
            icon: Icons.favorite,
            label: '',
            onTap: onLike,
            isDisabled: isSwiping,
            backgroundColor: colorTheme.primary,
            iconColor: Colors.white,
            size: 70,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isDisabled;
  final Color backgroundColor;
  final Color iconColor;
  final double size;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isDisabled,
    required this.backgroundColor,
    required this.iconColor,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: isDisabled ? null : onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: isDisabled ? Colors.grey.shade400 : backgroundColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: isDisabled ? Colors.grey.shade200 : iconColor,
              size: size * 0.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _SwipeIndicator extends StatelessWidget {
  final bool isLike;
  final ColorTheme colorTheme;

  const _SwipeIndicator({required this.isLike, required this.colorTheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      decoration: BoxDecoration(
        color: isLike ? colorTheme.primary : Colors.red,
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
            isLike ? 'SPARK' : 'CANCEL',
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

