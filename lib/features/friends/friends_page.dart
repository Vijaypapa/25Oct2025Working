import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/user_profile.dart';
import '../../core/providers.dart';
import '../messages/chat_screen.dart';
import '../user_profile_page/user_profile_page.dart';

final likedUsersProvider = StateProvider<List<UserProfile>>((ref) => []);

final usersWhoLikedMeProvider = StateProvider<List<UserProfile>>((ref) => [
  UserProfile(
    id: '1', name: 'Alex', age: 26, bio: 'Software Developer from Bangalore',
    photos: ['https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400'],
    interests: ['Coding', 'Music', 'Travel'], distance: 3.2, isOnline: true,
    lastSeen: DateTime.now(), isVerified: true, location: 'Bangalore', tags: ['Professional'],
  ),
  UserProfile(
    id: '2', name: 'Priya', age: 24, bio: 'Graphic Designer passionate about art',
    photos: ['https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400'],
    interests: ['Art', 'Design', 'Photography'], distance: 5.1, isOnline: false,
    lastSeen: DateTime.now(), isVerified: false, location: 'Mumbai', tags: ['Creative'],
  ),
  UserProfile(
    id: '3', name: 'Rahul', age: 28, bio: 'Fitness coach and nutrition expert',
    photos: ['https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400'],
    interests: ['Fitness', 'Health', 'Sports'], distance: 2.5, isOnline: true,
    lastSeen: DateTime.now(), isVerified: true, location: 'Delhi', tags: ['Fitness'],
  ),
  UserProfile(
    id: '4', name: 'Sneha', age: 25, bio: 'MBA graduate working in marketing',
    photos: ['https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400'],
    interests: ['Business', 'Travel', 'Food'], distance: 4.3, isOnline: true,
    lastSeen: DateTime.now(), isVerified: false, location: 'Pune', tags: ['Professional'],
  ),
  UserProfile(
    id: '5', name: 'Karan', age: 30, bio: 'Photographer and travel blogger',
    photos: ['https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400'],
    interests: ['Photography', 'Travel', 'Art'], distance: 6.7, isOnline: false,
    lastSeen: DateTime.now(), isVerified: true, location: 'Goa', tags: ['Creative'],
  ),
  UserProfile(
    id: '6', name: 'Neha', age: 22, bio: 'Computer science student',
    photos: ['https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?w=400'],
    interests: ['Coding', 'Music', 'Dance'], distance: 1.8, isOnline: true,
    lastSeen: DateTime.now(), isVerified: false, location: 'Chennai', tags: ['Student'],
  ),
  UserProfile(
    id: '7', name: 'Aarav', age: 27, bio: 'Digital marketer and content creator',
    photos: ['https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400'],
    interests: ['Marketing', 'Content', 'Travel'], distance: 3.8, isOnline: true,
    lastSeen: DateTime.now(), isVerified: true, location: 'Hyderabad', tags: ['Professional'],
  ),
  UserProfile(
    id: '8', name: 'Isha', age: 23, bio: 'Fashion designer and artist',
    photos: ['https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400'],
    interests: ['Fashion', 'Art', 'Design'], distance: 2.2, isOnline: false,
    lastSeen: DateTime.now(), isVerified: false, location: 'Mumbai', tags: ['Creative'],
  ),
  UserProfile(
    id: '9', name: 'Vikram', age: 29, bio: 'Startup founder and tech enthusiast',
    photos: ['https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400'],
    interests: ['Tech', 'Business', 'Innovation'], distance: 4.1, isOnline: true,
    lastSeen: DateTime.now(), isVerified: true, location: 'Bangalore', tags: ['Professional'],
  ),
  UserProfile(
    id: '10', name: 'Ananya', age: 24, bio: 'Yoga instructor and wellness coach',
    photos: ['https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400'],
    interests: ['Yoga', 'Wellness', 'Meditation'], distance: 5.5, isOnline: true,
    lastSeen: DateTime.now(), isVerified: false, location: 'Pune', tags: ['Fitness'],
  ),
  UserProfile(
    id: '11', name: 'Rohan', age: 31, bio: 'Doctor and medical researcher',
    photos: ['https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400'],
    interests: ['Medicine', 'Research', 'Health'], distance: 3.2, isOnline: true,
    lastSeen: DateTime.now(), isVerified: true, location: 'Delhi', tags: ['Professional'],
  ),
  UserProfile(
    id: '12', name: 'Meera', age: 26, bio: 'Teacher and education activist',
    photos: ['https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?w=400'],
    interests: ['Education', 'Teaching', 'Books'], distance: 4.7, isOnline: false,
    lastSeen: DateTime.now(), isVerified: false, location: 'Kolkata', tags: ['Education'],
  ),
]);

class FriendsPage extends ConsumerStatefulWidget {
  const FriendsPage({super.key});

  @override
  ConsumerState<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends ConsumerState<FriendsPage> {
  String _selectedView = 'Liked You'; // Default view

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
            'Friends',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          centerTitle: false,
          automaticallyImplyLeading: false, // Remove back button
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Liked You Toggle
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedView = 'Liked You';
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedView == 'Liked You'
                            ? const Color(0xFFFF6B8B)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite,
                            size: 16,
                            color: _selectedView == 'Liked You'
                                ? Colors.white
                                : Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Liked You',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _selectedView == 'Liked You'
                                  ? Colors.white
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Online Toggle
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedView = 'Online';
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedView == 'Online'
                            ? const Color(0xFFFF6B8B)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.online_prediction,
                            size: 16,
                            color: _selectedView == 'Online'
                                ? Colors.white
                                : Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Online',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _selectedView == 'Online'
                                  ? Colors.white
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: _selectedView == 'Liked You'
            ? const _LikedYouTab()
            : _TrendyOnlineTab(),
      ),
    );
  }
}

class _LikedYouTab extends ConsumerWidget {
  const _LikedYouTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersWhoLikedMe = ref.watch(usersWhoLikedMeProvider);

    if (usersWhoLikedMe.isEmpty) {
      return _buildEmptyState();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _buildCompactGrid(usersWhoLikedMe),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactGrid(List<UserProfile> users) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 columns per row
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.85, // Slightly taller for better proportions
      ),
      itemCount: users.length,
      itemBuilder: (context, index) => _CompactLikedUserCard(user: users[index]),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF6B8B), Color(0xFFFF8E53)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_border,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Likes Yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'When someone likes you,\nthey will appear here',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactLikedUserCard extends ConsumerWidget {
  final UserProfile user;

  const _CompactLikedUserCard({
    required this.user,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _openUserProfile(context, user),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Profile image - Optimized size
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(user.photos.first),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // Gradient overlay for text readability - Extended to cover action buttons area
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 80, // Increased to cover text + action buttons
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(14),
                    bottomRight: Radius.circular(14),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.9), // Darker at bottom
                      Colors.black.withOpacity(0.6), // Medium opacity
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),

            // User info at bottom - Above action buttons
            Positioned(
              left: 8,
              bottom: 40, // Positioned above action buttons
              right: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and age - Single line
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${user.name.split(' ')[0]}, ${user.age}', // Show only first name
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (user.isVerified)
                        const Icon(Icons.verified,
                            color: Colors.blue, size: 12),
                    ],
                  ),

                  const SizedBox(height: 2),

                  // Profession - Single line
                  Text(
                    _getCompactUserProfession(user),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Location - Single line
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 8, color: Colors.white70),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          _getCompactLocation(user),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 9,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Message and Cancel buttons - Positioned at bottom center
            Positioned(
              bottom: 8, // At the very bottom
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center, // Center horizontally
                children: [
                  // Cancel button - Left side
                  _SmallCircleActionButton(
                    icon: Icons.close,
                    iconColor: Colors.black,
                    backgroundColor: Colors.white,
                    onTap: () => _removeUser(context, ref, user),
                  ),

                  const SizedBox(width: 16), // Space between buttons

                  // Message button - Right side
                  _SmallCircleActionButton(
                    icon: Icons.chat_bubble_outline,
                    iconColor: Colors.white,
                    backgroundColor: const Color(0xFFFF6B8B),
                    onTap: () => _startChat(context, ref, user),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCompactUserProfession(UserProfile user) {
    final bio = user.bio ?? '';
    if (bio.toLowerCase().contains('software') || bio.toLowerCase().contains('developer')) {
      return 'Developer';
    } else if (bio.toLowerCase().contains('fitness') || bio.toLowerCase().contains('coach')) {
      return 'Fitness Coach';
    } else if (bio.toLowerCase().contains('graphic') || bio.toLowerCase().contains('designer')) {
      return 'Designer';
    } else if (bio.toLowerCase().contains('photographer') || bio.toLowerCase().contains('blogger')) {
      return 'Photographer';
    } else if (bio.toLowerCase().contains('mba') || bio.toLowerCase().contains('marketing')) {
      return 'Marketing';
    } else if (bio.toLowerCase().contains('student')) {
      return 'Student';
    } else if (bio.toLowerCase().contains('nutrition') || bio.toLowerCase().contains('expert')) {
      return 'Nutrition';
    } else if (bio.toLowerCase().contains('yoga') || bio.toLowerCase().contains('wellness')) {
      return 'Wellness';
    } else if (bio.toLowerCase().contains('doctor') || bio.toLowerCase().contains('medical')) {
      return 'Medical';
    } else if (bio.toLowerCase().contains('teacher') || bio.toLowerCase().contains('education')) {
      return 'Teacher';
    } else {
      return 'Professional';
    }
  }

  String _getCompactLocation(UserProfile user) {
    if (user.location?.isNotEmpty == true) {
      final location = user.location!;
      if (location.contains(',')) {
        return location.split(',')[0];
      }
      return location;
    }
    return '${user.distance}km';
  }

  void _openUserProfile(BuildContext context, UserProfile user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserProfilePage(
          user: user,
          isFromLikedYouTab: true,
        ),
      ),
    );
  }

  void _startChat(BuildContext context, WidgetRef ref, UserProfile user) {
    final connectedUsers = ref.read(connectedUsersProvider.notifier);
    final currentConnected = ref.read(connectedUsersProvider);

    if (!currentConnected.any((u) => u.id == user.id)) {
      connectedUsers.state = [...currentConnected, user];
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(user: user),
      ),
    );
  }

  void _removeUser(BuildContext context, WidgetRef ref, UserProfile user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove User'),
        content: Text('Remove ${user.name} from your likes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final usersWhoLikedMe = ref.read(usersWhoLikedMeProvider.notifier);
              final currentUsers = ref.read(usersWhoLikedMeProvider);
              usersWhoLikedMe.state = currentUsers.where((u) => u.id != user.id).toList();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B8B)),
            child: const Text('Remove', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _SmallCircleActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _SmallCircleActionButton({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32, // Slightly larger for better touch target
        height: 32, // Slightly larger for better touch target
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: 16, // Slightly larger for visibility
        ),
      ),
    );
  }
}

class _TrendyOnlineTab extends ConsumerStatefulWidget {
  @override
  ConsumerState<_TrendyOnlineTab> createState() => _TrendyOnlineTabState();
}

class _TrendyOnlineTabState extends ConsumerState<_TrendyOnlineTab> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Echo Clusters',
    'AI Sparks',
    'Digital Nomads',
    'Tech Explorers'
  ];

  final List<OnlineUser> _onlineUsers = [
    OnlineUser(
      name: 'Kira',
      age: 28,
      location: 'Neuro City',
      status: 'Drawing neural architectures',
      photo: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400',
      isOnline: true,
      interests: ['AI', 'Art', 'Neuroscience'],
      category: 'Echo Clusters',
    ),
    OnlineUser(
      name: 'Leo',
      age: 25,
      location: 'Digital Hub',
      status: 'Coding quantum algorithms',
      photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      isOnline: true,
      interests: ['Quantum Computing', 'Physics', 'Startups'],
      category: 'Tech Pioneers',
    ),
    OnlineUser(
      name: 'Maya',
      age: 27,
      location: 'Eco Valley',
      status: 'Planting urban forests',
      photo: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      isOnline: true,
      interests: ['Sustainability', 'Gardening', 'Yoga'],
      category: 'Green Warriors',
    ),
    OnlineUser(
      name: 'Alex',
      age: 29,
      location: 'Music District',
      status: 'Producing electronic symphony',
      photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      isOnline: true,
      interests: ['Music Production', 'DJing', 'Sound Design'],
      category: 'Sonic Creators',
    ),
    OnlineUser(
      name: 'Zara',
      age: 24,
      location: 'Fashion Quarter',
      status: 'Designing sustainable fashion',
      photo: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      isOnline: true,
      interests: ['Fashion Design', 'Ethical Fashion', 'Photography'],
      category: 'Style Innovators',
    ),
    OnlineUser(
      name: 'Rio',
      age: 26,
      location: 'Adventure Peak',
      status: 'Planning mountain expedition',
      photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      isOnline: true,
      interests: ['Rock Climbing', 'Hiking', 'Photography'],
      category: 'Outdoor Explorers',
    ),
    OnlineUser(
      name: 'Luna',
      age: 30,
      location: 'Cosmic Observatory',
      status: 'Observing distant galaxies',
      photo: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      isOnline: true,
      interests: ['Astronomy', 'Astrophotography', 'Physics'],
      category: 'Space Enthusiasts',
    ),
    OnlineUser(
      name: 'Kai',
      age: 23,
      location: 'Startup Alley',
      status: 'Building the next unicorn',
      photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      isOnline: true,
      interests: ['Entrepreneurship', 'Fintech', 'Blockchain'],
      category: 'Future Leaders',
    ),
    OnlineUser(
      name: 'Sofia',
      age: 31,
      location: 'Medical Center',
      status: 'Researching new therapies',
      photo: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      isOnline: true,
      interests: ['Medical Research', 'Biohacking', 'Wellness'],
      category: 'Health Pioneers',
    ),
    OnlineUser(
      name: 'Rohan',
      age: 28,
      location: 'Gaming Arena',
      status: 'Streaming live gameplay',
      photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      isOnline: true,
      interests: ['Gaming', 'Streaming', 'Game Development'],
      category: 'Digital Entertainers',
    ),
    OnlineUser(
      name: 'Chloe',
      age: 25,
      location: 'Art District',
      status: 'Creating digital art',
      photo: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      isOnline: true,
      interests: ['Digital Art', 'NFTs', 'Animation'],
      category: 'Creative Visionaries',
    ),
    OnlineUser(
      name: 'Max',
      age: 29,
      location: 'Sports Complex',
      status: 'Training for marathon',
      photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      isOnline: true,
      interests: ['Marathon Running', 'Nutrition', 'Fitness'],
      category: 'Athletic Achievers',
    ),
    OnlineUser(
      name: 'Aria',
      age: 26,
      location: 'Literature Lane',
      status: 'Writing sci-fi novel',
      photo: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      isOnline: true,
      interests: ['Writing', 'Reading', 'Philosophy'],
      category: 'Literary Minds',
    ),
    OnlineUser(
      name: 'Ethan',
      age: 27,
      location: 'Robotics Lab',
      status: 'Programming humanoid robots',
      photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      isOnline: true,
      interests: ['Robotics', 'AI Ethics', '3D Printing'],
      category: 'Tech Innovators',
    ),
    OnlineUser(
      name: 'Ivy',
      age: 24,
      location: 'Culinary Square',
      status: 'Experimenting with fusion cuisine',
      photo: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      isOnline: true,
      interests: ['Cooking', 'Food Photography', 'Mixology'],
      category: 'Food Artists',
    ),
    OnlineUser(
      name: 'Noah',
      age: 30,
      location: 'Film Studio',
      status: 'Directing short film',
      photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      isOnline: true,
      interests: ['Film Making', 'Cinematography', 'Screenwriting'],
      category: 'Storytellers',
    ),
    OnlineUser(
      name: 'Zoe',
      age: 25,
      location: 'Wellness Center',
      status: 'Teaching meditation class',
      photo: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      isOnline: true,
      interests: ['Meditation', 'Mindfulness', 'Yoga'],
      category: 'Wellness Guides',
    ),
    OnlineUser(
      name: 'Milo',
      age: 28,
      location: 'Photography Studio',
      status: 'Editing wildlife shots',
      photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      isOnline: true,
      interests: ['Wildlife Photography', 'Conservation', 'Travel'],
      category: 'Visual Storytellers',
    ),
    OnlineUser(
      name: 'Lily',
      age: 26,
      location: 'Language Institute',
      status: 'Learning 5th language',
      photo: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      isOnline: true,
      interests: ['Languages', 'Cultural Exchange', 'Translation'],
      category: 'Global Citizens',
    ),
    OnlineUser(
      name: 'Finn',
      age: 29,
      location: 'Finance District',
      status: 'Analyzing market trends',
      photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      isOnline: true,
      interests: ['Investment', 'Cryptocurrency', 'Economics'],
      category: 'Finance Wizards',
    ),
  ];

  List<OnlineUser> get _filteredUsers {
    var filtered = _onlineUsers;

    if (_searchController.text.isNotEmpty) {
      final searchText = _searchController.text.toLowerCase();
      filtered = filtered.where((user) =>
      user.name.toLowerCase().contains(searchText) ||
          user.location.toLowerCase().contains(searchText) ||
          user.status.toLowerCase().contains(searchText) ||
          user.interests.any((interest) => interest.toLowerCase().contains(searchText))
      ).toList();
    }

    if (_selectedCategory != 'All') {
      filtered = filtered.where((user) => user.category == _selectedCategory).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = _filteredUsers;

    return Column(
      children: [
        // Search Bar
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[50],
          child: Column(
            children: [
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search nexus users...',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Colors.deepPurple.shade400,
                      size: 20,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (value) => setState(() {}),
                ),
              ),
            ],
          ),
        ),

        // Filters
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.grey[50],
          child: SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: _selectedCategory == category
                            ? LinearGradient(
                          colors: [
                            Colors.deepPurple.shade400,
                            Colors.blue.shade400,
                          ],
                        )
                            : null,
                        color: _selectedCategory == category
                            ? null
                            : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _selectedCategory == category
                              ? Colors.transparent
                              : Colors.grey.shade300,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          color: _selectedCategory == category
                              ? Colors.white
                              : Colors.grey.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Users List - Compact version
        Expanded(
          child: filteredUsers.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: filteredUsers.length,
            itemBuilder: (context, index) {
              final user = filteredUsers[index];
              return _CompactConnectionCard(
                user: user,
                onUserTap: () => _openUserProfile(context, user),
                onChatTap: () => _startChat(context, user),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.deepPurple.shade400,
                  Colors.blue.shade400,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.people_alt_outlined,
              size: 36,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No connections found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try different categories or search terms',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _openUserProfile(BuildContext context, OnlineUser onlineUser) {
    final userProfile = UserProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: onlineUser.name,
      age: onlineUser.age,
      bio: onlineUser.status,
      photos: [onlineUser.photo],
      interests: onlineUser.interests,
      distance: 0.0,
      isOnline: onlineUser.isOnline,
      lastSeen: DateTime.now(),
      isVerified: false,
      location: onlineUser.location,
      tags: onlineUser.interests.take(2).toList(),
      profession: onlineUser.category,
      company: '',
      education: '',
      isFavourite: false,
      isBlocked: false,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserProfilePage(
          user: userProfile,
          isFromLikedYouTab: false,
        ),
      ),
    );
  }

  void _startChat(BuildContext context, OnlineUser onlineUser) {
    final user = UserProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: onlineUser.name,
      age: onlineUser.age,
      bio: onlineUser.status,
      photos: [onlineUser.photo],
      interests: onlineUser.interests,
      distance: 0.0,
      isOnline: onlineUser.isOnline,
      lastSeen: DateTime.now(),
      isVerified: false,
      location: onlineUser.location,
      tags: onlineUser.interests.take(2).toList(),
      profession: onlineUser.category,
      company: '',
      education: '',
      isFavourite: false,
      isBlocked: false,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(user: user),
      ),
    );
  }
}

class _CompactConnectionCard extends StatelessWidget {
  final OnlineUser user;
  final VoidCallback onUserTap;
  final VoidCallback onChatTap;

  const _CompactConnectionCard({
    required this.user,
    required this.onUserTap,
    required this.onChatTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // User Avatar with Online Indicator - Smaller size
            GestureDetector(
              onTap: onUserTap,
              child: Stack(
                children: [
                  Container(
                    width: 50, // Reduced from 70 to 50
                    height: 50, // Reduced from 70 to 50
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: NetworkImage(user.photo),
                        fit: BoxFit.cover,
                      ),
                      border: Border.all(
                        color: Colors.deepPurple.shade100,
                        width: 1.5,
                      ),
                    ),
                  ),
                  if (user.isOnline)
                    Positioned(
                      right: 1,
                      bottom: 1,
                      child: Container(
                        width: 12, // Smaller online indicator
                        height: 12, // Smaller online indicator
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(width: 12), // Reduced spacing

            // User Info - Compact version
            Expanded(
              child: GestureDetector(
                onTap: onUserTap,
                behavior: HitTestBehavior.opaque,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 14, // Smaller font
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${user.age}',
                          style: TextStyle(
                            fontSize: 12, // Smaller font
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2), // Reduced spacing
                    Text(
                      user.status,
                      style: TextStyle(
                        fontSize: 11, // Smaller font
                        color: Colors.grey.shade700,
                        height: 1.2,
                      ),
                      maxLines: 1, // Single line to save space
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4), // Reduced spacing
                    Wrap(
                      spacing: 4, // Tighter spacing
                      children: user.interests.take(1).map((interest) { // Show only 1 interest
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            interest,
                            style: TextStyle(
                              color: Colors.deepPurple.shade700,
                              fontSize: 9, // Smaller font
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 8), // Reduced spacing

            // Connect Button - Smaller chat icon
            GestureDetector(
              onTap: onChatTap,
              child: Container(
                width: 36, // Smaller button
                height: 36, // Smaller button
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.deepPurple.shade400,
                      Colors.blue.shade400,
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurple.shade300.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.chat_bubble_outline,
                  color: Colors.white,
                  size: 18, // Smaller icon
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnlineUser {
  final String name;
  final int age;
  final String location;
  final String status;
  final String photo;
  final bool isOnline;
  final List<String> interests;
  final String category;

  OnlineUser({
    required this.name,
    required this.age,
    required this.location,
    required this.status,
    required this.photo,
    required this.isOnline,
    required this.interests,
    required this.category,
  });
}
