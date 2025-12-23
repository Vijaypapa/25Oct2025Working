import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/user_profile.dart';
import '../../core/models/verification.dart';
import '../../core/providers.dart';
import 'edit_profile_page.dart';
import 'photo_verification.dart';
import 'who_viewed_you_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final verificationStatus = ref.watch(verificationProvider);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Your Profile'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Enhanced Profile Header with Strength Meter
            _buildEnhancedProfileHeader(context, currentUser),
            const SizedBox(height: 20),

            // Stats Section
            _buildStatsSection(),
            const SizedBox(height: 20),

            // Light Theme Daily Goals Section
            _buildLightDailyGoals(context),
            const SizedBox(height: 20),

            // Viewed You Section
            _buildViewedYouSection(context),
            const SizedBox(height: 20),

            // Simplified Verification Section
            _buildSimpleVerificationSection(context, verificationStatus, ref),
          ],
        ),
      ),

      // Floating Action Button for Edit
      floatingActionButton: _buildAnimatedEditFAB(context, currentUser),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // Enhanced Profile Header with integrated strength meter
  Widget _buildEnhancedProfileHeader(BuildContext context, UserProfile user) {
    final strength = _calculateProfileStrength(user);
    final strengthLevel = _getStrengthLevel(strength);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple[50]!, Colors.blue[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Profile Avatar
              Consumer(
                builder: (context, ref, child) {
                  final currentUser = ref.watch(currentUserProvider);
                  return Stack(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.purple, width: 3),
                          image: currentUser.photos.isNotEmpty
                              ? DecorationImage(
                            image: NetworkImage(currentUser.photos.first),
                            fit: BoxFit.cover,
                          )
                              : const DecorationImage(
                            image: AssetImage('assets/default_avatar.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      if (user.isVerified)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.verified, size: 16, color: Colors.white),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(width: 16),

              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (user.isVerified)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified, size: 12, color: Colors.blue),
                                SizedBox(width: 4),
                                Text(
                                  'VERIFIED',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${user.age} years • ${user.location ?? 'Location not set'}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Profile Strength integrated in header
                    _buildEnhancedProfileStrength(context, user, strength, strengthLevel),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Big Edit Button
          _buildBigEditButton(context, user),
        ],
      ),
    );
  }

  // Enhanced Profile Strength with better UI
  Widget _buildEnhancedProfileStrength(BuildContext context, UserProfile user, double strength, StrengthLevel strengthLevel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.insights, color: Colors.purple, size: 16),
            const SizedBox(width: 8),
            Text(
              'Profile Strength: ${strengthLevel.name}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: strengthLevel.color,
              ),
            ),
            const Spacer(),
            Text(
              '${(strength * 100).round()}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: strengthLevel.color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOut,
              height: 8,
              width: MediaQuery.of(context).size.width * 0.7 * strength,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    strengthLevel.color,
                    strengthLevel.color.withOpacity(0.7),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          _getNextImprovement(user),
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  // Light Theme Daily Goals Section
  Widget _buildLightDailyGoals(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.purple, size: 20),
              SizedBox(width: 8),
              Text(
                'Daily Goals',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Spacer(),
              Text(
                '3/5 completed',
                style: TextStyle(
                  color: Colors.purple,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildLightGoalItem(context, 'Send 5 reactions', 3, 5, Icons.favorite, Colors.pink),
          const SizedBox(height: 12),
          _buildLightGoalItem(context, 'Update profile', 1, 1, Icons.edit, Colors.blue),
          const SizedBox(height: 12),
          _buildLightGoalItem(context, 'View 10 profiles', 7, 10, Icons.remove_red_eye, Colors.green),
          const SizedBox(height: 12),
          _buildLightGoalItem(context, 'Complete verification', 0, 1, Icons.verified, Colors.orange),
        ],
      ),
    );
  }

  Widget _buildLightGoalItem(BuildContext context, String goal, int completed, int total, IconData icon, Color color) {
    final progress = completed / total;
    final isCompleted = completed >= total;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Stack(
                  children: [
                    Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOut,
                      height: 6,
                      width: (MediaQuery.of(context).size.width - 120) * progress,
                      decoration: BoxDecoration(
                        color: isCompleted ? Colors.green : color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isCompleted ? Colors.green : color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$completed/$total',
              style: TextStyle(
                color: isCompleted ? Colors.white : color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (isCompleted) ...[
            const SizedBox(width: 8),
            Icon(Icons.check_circle, color: color, size: 16),
          ],
        ],
      ),
    );
  }

  // Simplified Verification Section with only Photo and Email options
  Widget _buildSimpleVerificationSection(BuildContext context, VerificationStatus verificationStatus, WidgetRef ref) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.verified_user, color: Colors.purple, size: 20),
              SizedBox(width: 8),
              Text(
                'Identity Verification',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (verificationStatus == VerificationStatus.approved)
            _buildVerifiedState()
          else if (verificationStatus == VerificationStatus.inProgress)
            _buildInProgressState()
          else
            _buildSimpleNotVerifiedState(context, ref),
        ],
      ),
    );
  }

  Widget _buildSimpleNotVerifiedState(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.security, color: Colors.orange, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Boost Your Trust Score',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Verified profiles get 3x more matches and build instant trust with other users.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 16),

              // Only Photo and Email Verification Options
              _buildSimpleVerificationOption(
                context,
                Icons.photo_camera,
                'Photo Verification',
                'Take a real-time selfie',
                Colors.blue,
                    () => _startPhotoVerification(context),
              ),
              const SizedBox(height: 12),
              _buildSimpleVerificationOption(
                context,
                Icons.email,
                'Email Verification',
                'Confirm your email address',
                Colors.purple,
                    () => _startEmailVerification(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            children: [
              Icon(Icons.lock, color: Colors.grey, size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your data is secure and encrypted. We never share your verification details.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSimpleVerificationOption(BuildContext context, IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }

  // Verification Methods
  void _startPhotoVerification(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PhotoVerificationPage(),
      ),
    );
  }

  void _startEmailVerification(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Email Verification'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.email, size: 48, color: Colors.purple),
              const SizedBox(height: 16),
              const Text('We will send a verification link to your email address.'),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // Implement email verification logic
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Verification email sent!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Send Verification'),
            ),
          ],
        );
      },
    );
  }

  // Keep existing methods that are still needed...
  Widget _buildAnimatedEditFAB(BuildContext context, UserProfile user) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      height: 56,
      width: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7B61FF), Color(0xFF9D4EDD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () => _navigateToEditPage(context, user, null),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.edit, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildBigEditButton(BuildContext context, UserProfile user) {
    return GestureDetector(
      onTap: () => _navigateToEditPage(context, user, null),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF7B61FF), Color(0xFF9D4EDD)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text(
              'Edit Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('30', 'Reactions', Icons.favorite),
          _buildStatItem('53', 'Added you', Icons.person_add),
          _buildStatItem('26', 'Viewed you', Icons.remove_red_eye),
          _buildStatItem('12', 'Matches', Icons.people),
        ],
      ),
    );
  }

  Widget _buildStatItem(String count, String label, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.purple.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.purple, size: 16),
        ),
        const SizedBox(height: 4),
        Text(
          count,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.purple,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildViewedYouSection(BuildContext context) {
    final sampleViewers = [
      UserProfile(
        id: '1', name: 'John Doe', age: 26,
        photos: ['https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400'],
        interests: ['Music', 'Travel'], distance: 2.1, isOnline: true,
        lastSeen: DateTime.now().subtract(const Duration(minutes: 5)),
        isVerified: true, location: 'New York', tags: ['Professional'],
        profession: 'Software Engineer', company: '', education: '',
        isFavourite: false, isBlocked: false,
      ),
      UserProfile(
        id: '2', name: 'Sarah Smith', age: 24,
        photos: ['https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400'],
        interests: ['Art', 'Dance'], distance: 3.5, isOnline: false,
        lastSeen: DateTime.now().subtract(const Duration(hours: 2)),
        isVerified: false, location: 'Chicago', tags: ['Creative'],
        profession: 'Graphic Designer', company: '', education: '',
        isFavourite: false, isBlocked: false,
      ),
    ];

    return Consumer(
      builder: (context, ref, child) {
        return GestureDetector(
          onTap: () {
            _navigateToWhoViewedYouPage(context, sampleViewers);
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.remove_red_eye, color: Colors.purple, size: 20),
                    SizedBox(width: 8),
                    Text(
                      '26 Viewed you',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    Row(
                      children: [
                        Text(
                          'See all',
                          style: TextStyle(
                            color: Colors.purple,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_ios, color: Colors.purple, size: 14),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 60,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildUserCircle('JD', Colors.blue, true),
                      _buildUserCircle('SS', Colors.green, false),
                      _buildUserCircle('MJ', Colors.orange, true),
                      _buildUserCircle('EW', Colors.purple, false),
                      Container(
                        width: 50,
                        height: 50,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '26+',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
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
  }

  Widget _buildUserCircle(String initials, Color color, bool isOnline) {
    return Stack(
      children: [
        Container(
          width: 50,
          height: 50,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: color),
          ),
          child: Center(
            child: Text(
              initials,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        if (isOnline)
          Positioned(
            top: 0,
            right: 8,
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 2)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVerifiedState() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified, color: Colors.green, size: 30),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile Verified',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                Text(
                  'Your identity has been confirmed',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.check_circle, color: Colors.green[400]),
        ],
      ),
    );
  }

  Widget _buildInProgressState() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue),
      ),
      child: Row(
        children: [
          const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.blue)),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verification in Progress',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                Text(
                  'We\'re reviewing your verification',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.access_time, color: Colors.blue),
        ],
      ),
    );
  }

  void _navigateToEditPage(BuildContext context, UserProfile user, String? section) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => EditProfilePage(
          user: user,
          scrollToSection: section,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _navigateToWhoViewedYouPage(BuildContext context, List<UserProfile> viewers) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WhoViewedYouPage(viewers: viewers),
      ),
    );
  }

  // Keep existing calculation methods
  double _calculateProfileStrength(UserProfile user) {
    double score = 0.0;

    // Photos (max 20 points)
    score += (user.photos.length / 10).clamp(0.0, 1.0) * 20;

    // Bio (max 15 points)
    if (user.bio != null && user.bio!.isNotEmpty) {
      score += user.bio!.length > 50 ? 15 : 10;
    }

    // Professional info (max 15 points)
    if (user.profession != null && user.profession!.isNotEmpty) score += 5;
    if (user.company != null && user.company!.isNotEmpty) score += 5;
    if (user.education != null && user.education!.isNotEmpty) score += 5;

    // Interests (max 20 points)
    score += (user.interests.length / 13).clamp(0.0, 1.0) * 20;

    // Location (max 10 points)
    if (user.location != null && user.location!.isNotEmpty) score += 10;

    // Verification (max 20 points)
    if (user.isVerified) score += 20;

    return (score / 100).clamp(0.0, 1.0);
  }

  StrengthLevel _getStrengthLevel(double strength) {
    if (strength >= 0.8) return StrengthLevel('Excellent', Colors.green);
    if (strength >= 0.6) return StrengthLevel('Good', Colors.blue);
    if (strength >= 0.4) return StrengthLevel('Average', Colors.orange);
    return StrengthLevel('Basic', Colors.red);
  }

  String _getNextImprovement(UserProfile user) {
    if (user.photos.isEmpty) return 'Add photos to improve your profile';
    if (user.bio == null || user.bio!.isEmpty) return 'Write a bio to stand out';
    if (user.interests.isEmpty) return 'Add interests to find better matches';
    if (user.profession == null || user.profession!.isEmpty) return 'Add your profession';
    if (!user.isVerified) return 'Get verified for more trust';
    return 'Your profile is looking great!';
  }
}

class StrengthLevel {
  final String name;
  final Color color;

  StrengthLevel(this.name, this.color);
}

