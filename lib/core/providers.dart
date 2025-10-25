import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import './models/user_profile.dart';
import './models/verification.dart';
import './models/message.dart';
import './models/friend_request.dart';
import './services/message_service.dart';
import './services/quota_service.dart';
import './services/verification_service.dart';

// Current User Provider
final currentUserProvider = StateProvider<UserProfile>((ref) {
  return UserProfile(
    id: 'current_user_id',
    name: 'Current User',
    age: 25,
    bio: 'This is my bio',
    photos: [],
    interests: ['Music', 'Travel', 'Sports'],
    distance: 0,
    isOnline: true,
    lastSeen: DateTime.now(),
    isVerified: false,
    location: 'Your Location',
    tags: ['Friendly', 'Adventurous'],
    profession: 'Developer',
    company: 'Tech Corp',
    education: 'University',
    isFavourite: false,
    isBlocked: false,
  );
});

// Chat List Provider
final chatListProvider = StreamProvider<List<UserProfile>>((ref) {
  return Stream.value([]);
});

// Quota Providers
final quotaUsageProvider = FutureProvider<Map<String, int>>((ref) async {
  return await QuotaService.getUsageStats();
});

final canLikeProvider = FutureProvider<bool>((ref) async {
  return await QuotaService.canLike();
});

final canSuperLikeProvider = FutureProvider<bool>((ref) async {
  return await QuotaService.canSuperLike();
});

final canMessageProvider = FutureProvider<bool>((ref) async {
  return await QuotaService.canMessage();
});

final canViewProfileProvider = FutureProvider.family<bool, bool>((ref, isVerified) async {
  return await QuotaService.canViewProfile(isVerified);
});

// Verification Provider
final verificationProvider = StateProvider<VerificationStatus>((ref) {
  return VerificationStatus.pending;
});

// Message Service Provider
final messageServiceProvider = Provider<MessageService>((ref) {
  return DefaultMessageService();
});

// Friend Request Providers
final friendRequestsProvider = StreamProvider<List<FriendRequest>>((ref) {
  return Stream.value([]);
});

final pendingRequestsCountProvider = Provider<int>((ref) {
  return 0;
});

// Verification Service Provider
final verificationServiceProvider = Provider<VerificationService>((ref) {
  return VerificationService();
});

// Favourite Users Provider
final favouriteUsersProvider = StateProvider<List<String>>((ref) {
  return [];
});

// Blocked Users Provider
final blockedUsersProvider = StateProvider<List<String>>((ref) {
  return [];
});

// Provider to check if a user is favourite
final isUserFavouriteProvider = Provider.family<bool, String>((ref, userId) {
  final favourites = ref.watch(favouriteUsersProvider);
  return favourites.contains(userId);
});

// Provider to check if a user is blocked
final isUserBlockedProvider = Provider.family<bool, String>((ref, userId) {
  final blocked = ref.watch(blockedUsersProvider);
  return blocked.contains(userId);
});

// Pending requests provider
final pendingRequestsProvider = StateProvider<List<UserProfile>>((ref) {
  return [
    UserProfile(
      id: '4',
      name: 'Emma Watson',
      age: 28,
      bio: 'Hi! I\'d like to connect with you',
      photos: ['https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400'],
      interests: ['Movies', 'Reading'],
      distance: 1.5,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: true,
      location: 'Los Angeles',
      tags: ['Actress'],
      profession: 'Actress',
      company: 'Hollywood',
      education: 'Brown University',
      isFavourite: false,
      isBlocked: false,
    ),
    UserProfile(
      id: '5',
      name: 'Alex Chen',
      age: 26,
      bio: 'We have similar interests!',
      photos: ['https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400'],
      interests: ['Photography', 'Hiking'],
      distance: 3.2,
      isOnline: false,
      lastSeen: DateTime.now().subtract(const Duration(hours: 1)),
      isVerified: false,
      location: 'San Francisco',
      tags: ['Photographer'],
      profession: 'Photographer',
      company: 'Freelance',
      education: 'Art School',
      isFavourite: false,
      isBlocked: false,
    ),
  ];
});

// Connected users provider (users who accepted requests) - UPDATED
final connectedUsersProvider = StateNotifierProvider<ConnectedUsersNotifier, List<UserProfile>>((ref) {
  return ConnectedUsersNotifier();
});

class ConnectedUsersNotifier extends StateNotifier<List<UserProfile>> {
  ConnectedUsersNotifier() : super([
    UserProfile(
      id: '1',
      name: 'John Doe',
      age: 28,
      bio: 'Hey there! How are you?',
      photos: ['https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400'],
      interests: ['Music', 'Sports'],
      distance: 1.2,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: true,
      location: 'New York',
      tags: ['Friendly'],
      profession: 'Designer',
      company: 'Studio',
      education: 'University',
      isFavourite: false,
      isBlocked: false,
    ),
    UserProfile(
      id: '2',
      name: 'Sarah Smith',
      age: 25,
      bio: 'See you tomorrow!',
      photos: ['https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400'],
      interests: ['Art', 'Travel'],
      distance: 2.5,
      isOnline: false,
      lastSeen: DateTime.now().subtract(const Duration(hours: 2)),
      isVerified: false,
      location: 'London',
      tags: ['Creative'],
      profession: 'Artist',
      company: 'Gallery',
      education: 'Art School',
      isFavourite: true,
      isBlocked: false,
    ),
    UserProfile(
      id: '3',
      name: 'Mike Johnson',
      age: 30,
      bio: 'Thanks for your help!',
      photos: ['https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400'],
      interests: ['Tech', 'Gaming'],
      distance: 0.8,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: true,
      location: 'Chicago',
      tags: ['Techie'],
      profession: 'Developer',
      company: 'Tech Corp',
      education: 'MIT',
      isFavourite: false,
      isBlocked: false,
    ),
  ]);

  void addUser(UserProfile user) {
    // Check if user already exists to avoid duplicates
    if (!state.any((existingUser) => existingUser.id == user.id)) {
      state = [...state, user];
    }
  }

  void removeUser(String userId) {
    state = state.where((user) => user.id != userId).toList();
  }

  void updateUser(UserProfile updatedUser) {
    state = state.map((user) => user.id == updatedUser.id ? updatedUser : user).toList();
  }
}

// People who added you
final pendingConnectionsProvider = StateProvider<List<UserProfile>>((ref) {
  return [
    UserProfile(
      id: '101',
      name: 'Sophia Martinez',
      age: 24,
      bio: 'Love traveling and meeting new people! ✈️',
      photos: ['https://images.unsplash.com/photo-1534751516642-a1af1ef26a56?w=400'],
      interests: ['Travel', 'Photography', 'Dance'],
      distance: 2.1,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: true,
      location: 'Miami',
      tags: ['Traveler', 'Photographer'],
      profession: 'Travel Blogger',
      company: 'Self-Employed',
      education: 'Journalism',
      isFavourite: false,
      isBlocked: false,
    ),
    UserProfile(
      id: '102',
      name: 'Ryan Chen',
      age: 27,
      bio: 'Tech enthusiast and gamer 🎮',
      photos: ['https://images.unsplash.com/photo-1519244703995-f4e0f30006d5?w=400'],
      interests: ['Gaming', 'Technology', 'Basketball'],
      distance: 5.3,
      isOnline: false,
      lastSeen: DateTime.now().subtract(const Duration(hours: 3)),
      isVerified: false,
      location: 'Seattle',
      tags: ['Gamer', 'Techie'],
      profession: 'Game Developer',
      company: 'GameStudio',
      education: 'Computer Science',
      isFavourite: false,
      isBlocked: false,
    ),
    UserProfile(
      id: '103',
      name: 'Isabella Rodriguez',
      age: 22,
      bio: 'University student and part-time model 📚',
      photos: ['https://images.unsplash.com/photo-1517841905240-472988babdf9?w=400'],
      interests: ['Study', 'Fashion', 'Yoga'],
      distance: 1.7,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: true,
      location: 'Los Angeles',
      tags: ['Student', 'Model'],
      profession: 'Student',
      company: 'University',
      education: 'Fashion Design',
      isFavourite: false,
      isBlocked: false,
    ),
  ];
});

// Users you've added back (mutual connections)
final addedBackUsersProvider = StateProvider<List<String>>((ref) {
  return [];
});

// Combined provider to check if a user is added back
final isUserAddedBackProvider = Provider.family<bool, String>((ref, userId) {
  final addedBackUsers = ref.watch(addedBackUsersProvider);
  return addedBackUsers.contains(userId);
});

// Verification providers
final verificationRequestProvider = StateProvider<VerificationRequest?>((ref) => null);
final isVerificationInProgressProvider = StateProvider<bool>((ref) => false);

// Chat conversations provider
final chatConversationsProvider = StateProvider<Map<String, List<Message>>>((ref) {
  return {};
});

// Provider to get messages for a specific user
final userMessagesProvider = Provider.family<List<Message>, String>((ref, userId) {
  final conversations = ref.watch(chatConversationsProvider);
  return conversations[userId] ?? [];
});

// Provider to get last message for a user
final lastMessageProvider = Provider.family<Message?, String>((ref, userId) {
  final messages = ref.watch(userMessagesProvider(userId));
  return messages.isNotEmpty ? messages.last : null;
});

// Theme Provider for Day/Night mode
final themeModeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.light; // Default to day mode
});

// Provider to check if dark mode is enabled
final isDarkModeProvider = Provider<bool>((ref) {
  return ref.watch(themeModeProvider) == ThemeMode.dark;
});

// Add these providers to your providers.dart
final likedUsersProvider = StateProvider<List<UserProfile>>((ref) => []);
final likedBackUsersProvider = StateProvider<List<String>>((ref) => []);

// Provider for current theme data
final appThemeProvider = Provider<ThemeData>((ref) {
  final isDarkMode = ref.watch(isDarkModeProvider);

  if (isDarkMode) {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: const Color(0xFF121212),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 2,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1E1E1E),
        selectedItemColor: Color(0xFF7B61FF),
        unselectedItemColor: Colors.grey,
      ),
      cardColor: const Color(0xFF1E1E1E),
      dialogBackgroundColor: const Color(0xFF1E1E1E),
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.purple,
        brightness: Brightness.dark,
      ),
    );
  } else {
    return ThemeData.light().copyWith(
      scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 2,
        foregroundColor: Colors.black,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: Color(0xFF7B61FF),
        unselectedItemColor: Colors.grey,
      ),
      cardColor: Colors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.purple,
        brightness: Brightness.light,
      ),
    );
  }
});