import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/user_profile.dart';
import '../../core/providers.dart';
import '../messages/chat_screen.dart';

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
  UserProfile(
    id: '13', name: 'Arjun', age: 32, bio: 'Architect and urban planner',
    photos: ['https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400'],
    interests: ['Architecture', 'Design', 'Travel'], distance: 2.8, isOnline: true,
    lastSeen: DateTime.now(), isVerified: true, location: 'Ahmedabad', tags: ['Creative'],
  ),
  UserProfile(
    id: '14', name: 'Pooja', age: 21, bio: 'Medical student and dancer',
    photos: ['https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400'],
    interests: ['Medicine', 'Dance', 'Music'], distance: 1.5, isOnline: false,
    lastSeen: DateTime.now(), isVerified: false, location: 'Lucknow', tags: ['Student'],
  ),
  UserProfile(
    id: '15', name: 'Sanjay', age: 35, bio: 'Investment banker and finance expert',
    photos: ['https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400'],
    interests: ['Finance', 'Business', 'Golf'], distance: 7.2, isOnline: true,
    lastSeen: DateTime.now(), isVerified: true, location: 'Gurgaon', tags: ['Professional'],
  ),
  UserProfile(
    id: '16', name: 'Divya', age: 27, bio: 'Chef and food blogger',
    photos: ['https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400'],
    interests: ['Cooking', 'Food', 'Travel'], distance: 3.9, isOnline: false,
    lastSeen: DateTime.now(), isVerified: false, location: 'Jaipur', tags: ['Creative'],
  ),
  UserProfile(
    id: '17', name: 'Raj', age: 29, bio: 'Mechanical engineer and car enthusiast',
    photos: ['https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400'],
    interests: ['Engineering', 'Cars', 'Technology'], distance: 5.6, isOnline: true,
    lastSeen: DateTime.now(), isVerified: true, location: 'Chennai', tags: ['Professional'],
  ),
  UserProfile(
    id: '18', name: 'Nisha', age: 24, bio: 'Journalist and writer',
    photos: ['https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?w=400'],
    interests: ['Writing', 'News', 'Politics'], distance: 2.1, isOnline: true,
    lastSeen: DateTime.now(), isVerified: false, location: 'Delhi', tags: ['Creative'],
  ),
  UserProfile(
    id: '19', name: 'Amit', age: 33, bio: 'Lawyer and legal consultant',
    photos: ['https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400'],
    interests: ['Law', 'Politics', 'Reading'], distance: 6.3, isOnline: false,
    lastSeen: DateTime.now(), isVerified: true, location: 'Mumbai', tags: ['Professional'],
  ),
  UserProfile(
    id: '20', name: 'Kavya', age: 22, bio: 'Fashion model and influencer',
    photos: ['https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400'],
    interests: ['Fashion', 'Modeling', 'Travel'], distance: 4.8, isOnline: true,
    lastSeen: DateTime.now(), isVerified: false, location: 'Bangalore', tags: ['Creative'],
  ),
]);

class FriendsPage extends ConsumerStatefulWidget {
  const FriendsPage({super.key});

  @override
  ConsumerState<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends ConsumerState<FriendsPage> with SingleTickerProviderStateMixin {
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: TabBar(
            controller: _tabController,
            indicatorColor: const Color(0xFFFF6B8B),
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: const Color(0xFFFF6B8B),
            unselectedLabelColor: Colors.grey,
            labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            unselectedLabelStyle: const TextStyle(fontSize: 12),
            tabs: const [
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite, size: 16),
                    SizedBox(width: 4),
                    Text('Liked You'),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.online_prediction, size: 16),
                    SizedBox(width: 4),
                    Text('Online'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _LikedYouTab(),
          _TrendyOnlineTab(),
        ],
      ),
    );
  }
}

class _LikedYouTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersWhoLikedMe = ref.watch(usersWhoLikedMeProvider);

    if (usersWhoLikedMe.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      padding: const EdgeInsets.all(4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
        childAspectRatio: 0.95, // Optimized for 6 profiles
      ),
      itemCount: usersWhoLikedMe.length,
      itemBuilder: (context, index) {
        final user = usersWhoLikedMe[index];
        return _LikedUserCard(user: user);
      },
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

class _LikedUserCard extends ConsumerWidget {
  final UserProfile user;

  const _LikedUserCard({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile image
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 115,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                  image: DecorationImage(
                    image: NetworkImage(user.photos.first),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              if (user.isOnline)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          // User info - directly under image
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and distance row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 2),
                    if (user.isVerified)
                      const Icon(Icons.verified, color: Colors.blue, size: 10),
                    Text(
                      '${user.distance}km',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                // Age and location
                const SizedBox(height: 1),
                Text(
                  '${user.age} yrs • ${user.location}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 9,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                // Bio - single line only
                if (user.bio != null && user.bio!.isNotEmpty)
                  Column(
                    children: [
                      const SizedBox(height: 1),
                      Text(
                        user.bio!,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 8,
                          height: 1.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // Action buttons - directly under user info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                // Chat button
                Expanded(
                  child: Container(
                    height: 24,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B8B), Color(0xFFFF8E53)],
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: IconButton(
                      onPressed: () => _startChat(context, ref, user),
                      icon: const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 12),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(width: 4),

                // Remove button
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: IconButton(
                    onPressed: () => _removeUser(context, ref, user),
                    icon: const Icon(Icons.close, color: Colors.grey, size: 12),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4), // Small bottom margin for the card
        ],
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

class _TrendyOnlineTab extends ConsumerStatefulWidget {
  @override
  ConsumerState<_TrendyOnlineTab> createState() => _TrendyOnlineTabState();
}

class _TrendyOnlineTabState extends ConsumerState<_TrendyOnlineTab> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedInterest = 'All';

  final List<String> _interests = [
    'All', 'Music', 'Sports', 'Travel', 'Gaming', 'Art', 'Food', 'Fitness'
  ];

  final List<OnlineUser> _onlineUsers = [
    OnlineUser(
      name: 'Aisa',
      age: 24,
      location: 'Indore',
      status: 'Single',
      photo: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400',
      isOnline: true,
      interests: ['Music', 'Travel'],
    ),
    OnlineUser(
      name: 'Rehana',
      age: 23,
      location: 'Bangalore',
      status: 'Single',
      photo: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      isOnline: true,
      interests: ['Sports', 'Fitness'],
    ),
    OnlineUser(
      name: 'Ayesha',
      age: 27,
      location: 'Ahmedabad',
      status: 'Divorced',
      photo: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      isOnline: true,
      interests: ['Travel', 'Food'],
    ),
    OnlineUser(
      name: 'Jiya',
      age: 28,
      location: 'Surat',
      status: 'Working as Others',
      photo: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
      isOnline: true,
      interests: ['Art', 'Music'],
    ),
    OnlineUser(
      name: 'Indira Das',
      age: 21,
      location: 'Kolkata',
      status: 'Student',
      photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      isOnline: true,
      interests: ['Gaming', 'Music'],
    ),
    OnlineUser(
      name: 'Nidhi',
      age: 35,
      location: 'Gurugram',
      status: 'Working as IT / Software Professional',
      photo: 'https://images.unsplash.com/photo-1488426862026-3ee34a7d66df?w=400',
      isOnline: true,
      interests: ['Tech', 'Sports'],
    ),
    OnlineUser(
      name: 'Afrin',
      age: 24,
      location: 'Ranchi',
      status: '',
      photo: 'https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?w=400',
      isOnline: true,
      interests: ['Travel', 'Food'],
    ),
    OnlineUser(
      name: 'Priya',
      age: 24,
      location: 'Guwahati',
      status: 'Married',
      photo: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
      isOnline: true,
      interests: ['Music', 'Art'],
    ),
    OnlineUser(
      name: 'Sneha',
      age: 26,
      location: 'Pune',
      status: 'Software Developer',
      photo: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400',
      isOnline: true,
      interests: ['Coding', 'Gaming'],
    ),
    OnlineUser(
      name: 'Kavya',
      age: 22,
      location: 'Mumbai',
      status: 'Model',
      photo: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      isOnline: true,
      interests: ['Fashion', 'Art'],
    ),
    OnlineUser(
      name: 'Ritu',
      age: 25,
      location: 'Chandigarh',
      status: 'Doctor',
      photo: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      isOnline: true,
      interests: ['Medicine', 'Dance'],
    ),
    OnlineUser(
      name: 'Mona',
      age: 29,
      location: 'Nagpur',
      status: 'Teacher',
      photo: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
      isOnline: true,
      interests: ['Education', 'Reading'],
    ),
    OnlineUser(
      name: 'Sunita',
      age: 31,
      location: 'Bhopal',
      status: 'Entrepreneur',
      photo: 'https://images.unsplash.com/photo-1488426862026-3ee34a7d66df?w=400',
      isOnline: true,
      interests: ['Business', 'Travel'],
    ),
    OnlineUser(
      name: 'Poonam',
      age: 20,
      location: 'Patna',
      status: 'College Student',
      photo: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400',
      isOnline: true,
      interests: ['Study', 'Music'],
    ),
    OnlineUser(
      name: 'Anjali',
      age: 27,
      location: 'Coimbatore',
      status: 'Architect',
      photo: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      isOnline: true,
      interests: ['Design', 'Art'],
    ),
    OnlineUser(
      name: 'Bhavna',
      age: 33,
      location: 'Vadodara',
      status: 'Marketing Manager',
      photo: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      isOnline: true,
      interests: ['Marketing', 'Shopping'],
    ),
    OnlineUser(
      name: 'Chandni',
      age: 19,
      location: 'Kanpur',
      status: 'Fashion Student',
      photo: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
      isOnline: true,
      interests: ['Fashion', 'Makeup'],
    ),
    OnlineUser(
      name: 'Deepika',
      age: 28,
      location: 'Visakhapatnam',
      status: 'Yoga Instructor',
      photo: 'https://images.unsplash.com/photo-1488426862026-3ee34a7d66df?w=400',
      isOnline: true,
      interests: ['Yoga', 'Meditation'],
    ),
    OnlineUser(
      name: 'Esha',
      age: 24,
      location: 'Thane',
      status: 'Graphic Designer',
      photo: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400',
      isOnline: true,
      interests: ['Design', 'Photography'],
    ),
    OnlineUser(
      name: 'Fatima',
      age: 26,
      location: 'Ludhiana',
      status: 'Business Owner',
      photo: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      isOnline: true,
      interests: ['Business', 'Travel'],
    ),
  ];

  List<OnlineUser> get _filteredUsers {
    var filtered = _onlineUsers;

    if (_searchController.text.isNotEmpty) {
      final searchText = _searchController.text.toLowerCase();
      filtered = filtered.where((user) =>
      user.name.toLowerCase().contains(searchText) ||
          user.location.toLowerCase().contains(searchText) ||
          user.status.toLowerCase().contains(searchText)
      ).toList();
    }

    if (_selectedInterest != 'All') {
      filtered = filtered.where((user) =>
          user.interests.contains(_selectedInterest)
      ).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = _filteredUsers;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          color: Colors.grey[50],
          child: Column(
            children: [
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey[300]!),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search people...',
                    hintStyle: const TextStyle(color: Colors.grey, fontSize: 12),
                    prefixIcon: const Icon(Icons.search, color: Color(0xFFFF6B8B), size: 18),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onChanged: (value) => setState(() {}),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 32,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _interests.length,
                  itemBuilder: (context, index) {
                    final interest = _interests[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedInterest = interest;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _selectedInterest == interest
                                ? const Color(0xFFFF6B8B)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _selectedInterest == interest
                                  ? const Color(0xFFFF6B8B)
                                  : Colors.grey[300]!,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 3,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            interest,
                            style: TextStyle(
                              color: _selectedInterest == interest
                                  ? Colors.white
                                  : Colors.grey[700],
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: filteredUsers.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
            padding: const EdgeInsets.only(top: 4),
            itemCount: filteredUsers.length,
            itemBuilder: (context, index) {
              final user = filteredUsers[index];
              return _TrendyUserListItem(user: user);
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
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF6B8B), Color(0xFFFF8E53)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.people_outline,
              size: 32,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'No users found',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try different filters or search terms',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),
        ],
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

  OnlineUser({
    required this.name,
    required this.age,
    required this.location,
    required this.status,
    required this.photo,
    required this.isOnline,
    required this.interests,
  });
}

class _TrendyUserListItem extends ConsumerWidget {
  final OnlineUser user;

  const _TrendyUserListItem({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: NetworkImage(user.photo),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                if (user.isOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.fromBorderSide(
                          BorderSide(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${user.age}, ${user.location}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  if (user.status.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      user.status,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            GestureDetector(
              onTap: () => _startChat(context, user),
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B8B), Color(0xFFFF8E53)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B8B).withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'Chattrix',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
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
      tags: [],
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(user: user),
      ),
    );
  }
}
