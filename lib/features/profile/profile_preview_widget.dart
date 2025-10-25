import 'package:flutter/material.dart';
import 'dart:io';

// Define UserProfile class since it's missing
class UserProfile {
  final String id;
  final String name;
  final int age;
  final String? bio;
  final List<String> photos;
  final List<String> interests;
  final double distance;
  final bool isOnline;
  final DateTime lastSeen;
  final bool isVerified;
  final String? location;
  final List<String> tags;
  final String? profession;
  final String? company;
  final String? education;
  final bool isFavourite;
  final bool isBlocked;

  UserProfile({
    required this.id,
    required this.name,
    required this.age,
    this.bio,
    required this.photos,
    required this.interests,
    required this.distance,
    required this.isOnline,
    required this.lastSeen,
    required this.isVerified,
    this.location,
    required this.tags,
    this.profession,
    this.company,
    this.education,
    required this.isFavourite,
    required this.isBlocked,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    int? age,
    String? bio,
    List<String>? photos,
    List<String>? interests,
    double? distance,
    bool? isOnline,
    DateTime? lastSeen,
    bool? isVerified,
    String? location,
    List<String>? tags,
    String? profession,
    String? company,
    String? education,
    bool? isFavourite,
    bool? isBlocked,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      bio: bio ?? this.bio,
      photos: photos ?? this.photos,
      interests: interests ?? this.interests,
      distance: distance ?? this.distance,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      isVerified: isVerified ?? this.isVerified,
      location: location ?? this.location,
      tags: tags ?? this.tags,
      profession: profession ?? this.profession,
      company: company ?? this.company,
      education: education ?? this.education,
      isFavourite: isFavourite ?? this.isFavourite,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}

class ProfilePreviewWidget extends StatefulWidget {
  final UserProfile user;

  const ProfilePreviewWidget({super.key, required this.user});

  @override
  State<ProfilePreviewWidget> createState() => _ProfilePreviewWidgetState();
}

class _ProfilePreviewWidgetState extends State<ProfilePreviewWidget> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header with close button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  'Profile Preview',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Header Section with Tinder-style photo gallery
                  _buildTinderStyleProfileHeader(context),
                  const SizedBox(height: 20),

                  // Tags Section
                  if (widget.user.tags.isNotEmpty) ...[
                    _buildTagsSection(),
                    const SizedBox(height: 20),
                  ],

                  // About Section
                  if (widget.user.bio != null && widget.user.bio!.isNotEmpty) ...[
                    _buildAboutSection(),
                    const SizedBox(height: 20),
                  ],

                  // Lifestyle Section
                  _buildLifestyleSection(),
                  const SizedBox(height: 20),

                  // Interests Section
                  if (widget.user.interests.isNotEmpty) ...[
                    _buildInterestsSection(),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTinderStyleProfileHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tinder-style Photo Gallery
        if (widget.user.photos.isNotEmpty) ...[
          _buildTinderPhotoGallery(context),
          const SizedBox(height: 16),
        ],

        // Basic Info
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Image (small avatar)
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.purple, width: 2),
                image: widget.user.photos.isNotEmpty
                    ? DecorationImage(
                  image: _getImageProvider(widget.user.photos.first),
                  fit: BoxFit.cover,
                )
                    : const DecorationImage(
                  image: AssetImage('assets/default_avatar.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Basic Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Verified Badge and Name
                  Row(
                    children: [
                      Text(
                        widget.user.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (widget.user.isVerified)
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

                  // Age and Location
                  Text(
                    '${widget.user.age} years • ${widget.user.location ?? 'Location not set'}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Profession and Education
                  if (widget.user.profession != null) ...[
                    Text(
                      widget.user.profession!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ],

                  if (widget.user.company != null) ...[
                    Text(
                      widget.user.company!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],

                  if (widget.user.education != null) ...[
                    Text(
                      widget.user.education!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Stats Row
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Photos', widget.user.photos.length.toString()),
              _buildStatItem('Interests', widget.user.interests.length.toString()),
              _buildStatItem('Tags', widget.user.tags.length.toString()),
              _buildStatItem('Distance', '${widget.user.distance}km'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTinderPhotoGallery(BuildContext context) {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.black,
      ),
      child: Stack(
        children: [
          // Current Photo
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: _getImageProvider(widget.user.photos[_currentIndex]),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Photo Indicator Bar (like Tinder)
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: _buildPhotoIndicatorBar(_currentIndex, widget.user.photos.length),
          ),

          // Tap Areas for Navigation
          Positioned.fill(
            child: Row(
              children: [
                // Left tap area for previous photo
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (_currentIndex > 0) {
                        setState(() {
                          _currentIndex--;
                        });
                      }
                    },
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),
                ),

                // Right tap area for next photo
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (_currentIndex < widget.user.photos.length - 1) {
                        setState(() {
                          _currentIndex++;
                        });
                      }
                    },
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // User Info Overlay (like Tinder)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.user.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${widget.user.age}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (widget.user.interests.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: widget.user.interests.take(3).map((interest) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          interest,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      )).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Photo Counter
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_currentIndex + 1}/${widget.user.photos.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoIndicatorBar(int currentIndex, int totalPhotos) {
    return Row(
      children: List.generate(totalPhotos, (index) {
        return Expanded(
          child: Container(
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: currentIndex == index
                  ? Colors.white
                  : Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  ImageProvider _getImageProvider(String imagePath) {
    bool isLocalFile(String path) {
      return path.startsWith('/') || path.startsWith('file://') || !path.startsWith('http');
    }

    if (isLocalFile(imagePath)) {
      return FileImage(File(imagePath));
    } else {
      return NetworkImage(imagePath);
    }
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.purple,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildTagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tags',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.user.tags.map((tag) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.purple[50],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.purple[100]!),
            ),
            child: Text(
              tag,
              style: const TextStyle(
                color: Colors.purple,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'About',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.user.bio!,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildLifestyleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lifestyle',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildLifestyleChip('Pets', 'Dog lover'),
            _buildLifestyleChip('Drinking', 'Socially'),
            _buildLifestyleChip('Smoking', 'Non-smoker'),
            _buildLifestyleChip('Workout', '3 times/week'),
            _buildLifestyleChip('Diet', 'Vegetarian'),
            _buildLifestyleChip('Sleep', 'Night owl'),
          ],
        ),
      ],
    );
  }

  Widget _buildLifestyleChip(String category, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            category,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Interests',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.user.interests.map((interest) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.blue[100]!),
            ),
            child: Text(
              interest,
              style: const TextStyle(
                color: Colors.blue,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          )).toList(),
        ),
      ],
    );
  }
}