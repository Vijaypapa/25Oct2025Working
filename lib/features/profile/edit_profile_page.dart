import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/models/user_profile.dart';
import '../../core/providers.dart';

// ... (Keep ProfilePreviewWidget and ImageGalleryScreen classes exactly as they are)
// ProfilePreviewWidget class
class ProfilePreviewWidget extends StatelessWidget {
  final UserProfile user;

  const ProfilePreviewWidget({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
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
                children: [
                  _buildProfileAvatar(context),
                  const SizedBox(height: 20),
                  _buildBasicInfo(),
                  const SizedBox(height: 20),
                  _buildUserDetails(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar(BuildContext context) {
    final hasPhotos = user.photos.isNotEmpty;
    final profileImage = hasPhotos ? user.photos.first : 'assets/default_avatar.png';

    bool isLocalFile(String path) {
      return path.startsWith('/') || path.startsWith('file://') || !path.startsWith('http');
    }

    Widget buildAvatarImage() {
      if (!hasPhotos) {
        return Container(
          color: Colors.grey[300],
          child: const Icon(
            Icons.person,
            size: 50,
            color: Colors.grey,
          ),
        );
      }

      if (isLocalFile(profileImage)) {
        return Image.file(
          File(profileImage),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[300],
              child: const Icon(
                Icons.error,
                size: 30,
                color: Colors.red,
              ),
            );
          },
        );
      } else {
        return Image.network(
          profileImage,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[300],
              child: const Icon(
                Icons.error,
                size: 30,
                color: Colors.red,
              ),
            );
          },
        );
      }
    }

    return GestureDetector(
      onTap: hasPhotos ? () => _openImageGallery(context) : null,
      child: Stack(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.purple,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withOpacity(0.3),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipOval(
              child: buildAvatarImage(),
            ),
          ),

          if (hasPhotos)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.purple,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.photo_library,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),

          if (user.isVerified)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openImageGallery(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageGalleryScreen(
          user: user,
          initialIndex: 0,
        ),
      ),
    );
  }

  Widget _buildBasicInfo() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              user.name,
              style: const TextStyle(
                fontSize: 24,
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
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),

        const SizedBox(height: 8),
        if (user.photos.isNotEmpty)
          Text(
            '${user.photos.length} photos • Tap profile picture to view',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
      ],
    );
  }

  Widget _buildUserDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (user.profession != null || user.company != null || user.education != null) ...[
          _buildDetailSection(
            title: 'Professional Information',
            icon: Icons.work,
            children: [
              if (user.profession != null)
                _buildDetailItem('Profession', user.profession!),
              if (user.company != null)
                _buildDetailItem('Company', user.company!),
              if (user.education != null)
                _buildDetailItem('Education', user.education!),
            ],
          ),
          const SizedBox(height: 20),
        ],

        if (user.bio != null && user.bio!.isNotEmpty) ...[
          _buildDetailSection(
            title: 'About',
            icon: Icons.info,
            children: [
              Text(
                user.bio!,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  height: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],

        if (user.interests.isNotEmpty) ...[
          _buildDetailSection(
            title: 'Interests',
            icon: Icons.interests,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: user.interests.map((interest) => Container(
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
          ),
          const SizedBox(height: 20),
        ],

        if (user.tags.isNotEmpty) ...[
          _buildDetailSection(
            title: 'Tags',
            icon: Icons.tag,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: user.tags.map((tag) => Container(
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
          ),
          const SizedBox(height: 20),
        ],

        _buildDetailSection(
          title: 'Lifestyle',
          icon: Icons.favorite,
          children: [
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
        ),
      ],
    );
  }

  Widget _buildDetailSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.purple),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLifestyleChip(String category, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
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
}

// ImageGalleryScreen class
class ImageGalleryScreen extends StatefulWidget {
  final UserProfile user;
  final int initialIndex;

  const ImageGalleryScreen({
    super.key,
    required this.user,
    required this.initialIndex,
  });

  @override
  State<ImageGalleryScreen> createState() => _ImageGalleryScreenState();
}

class _ImageGalleryScreenState extends State<ImageGalleryScreen> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool _isLocalFile(String imagePath) {
    return imagePath.startsWith('/') || imagePath.startsWith('file://') || !imagePath.startsWith('http');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.user.photos.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final imagePath = widget.user.photos[index];

              return InteractiveViewer(
                panEnabled: true,
                scaleEnabled: true,
                child: _isLocalFile(imagePath)
                    ? Image.file(
                  File(imagePath),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildErrorWidget(index, 'Local file not found');
                  },
                )
                    : Image.network(
                  imagePath,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return _buildErrorWidget(index, 'Failed to load image');
                  },
                ),
              );
            },
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            right: 20,
            child: _buildScrollIndicator(),
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  if (widget.user.isVerified)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified, size: 12, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'VERIFIED',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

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
                  const SizedBox(height: 4),
                  Text(
                    '${widget.user.age} years • ${widget.user.location ?? 'Location not set'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (widget.user.interests.isNotEmpty)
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
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollIndicator() {
    final totalImages = widget.user.photos.length;
    if (totalImages <= 1) return const SizedBox.shrink();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(totalImages, (index) {
            return Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentIndex == index ? Colors.white : Colors.white.withOpacity(0.5),
              ),
            );
          }),
        ),

        const SizedBox(height: 8),

        Container(
          width: double.infinity,
          height: 3,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: (MediaQuery.of(context).size.width - 40) * (_currentIndex + 1) / totalImages,
                height: 3,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 4),

        Text(
          '${_currentIndex + 1}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorWidget(int index, String errorMessage) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, color: Colors.white, size: 50),
          const SizedBox(height: 10),
          Text(
            errorMessage,
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            'Image ${index + 1}',
            style: const TextStyle(color: Colors.white54),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              setState(() {});
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

// UPDATED EditProfilePage class with section navigation
// UPDATED EditProfilePage class with section navigation
class EditProfilePage extends ConsumerStatefulWidget {
  final UserProfile user;
  final String? scrollToSection;

  const EditProfilePage({
    super.key,
    required this.user,
    this.scrollToSection,
  });

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _bioController;
  late TextEditingController _professionController;
  late TextEditingController _companyController;
  late TextEditingController _educationController;
  late TextEditingController _locationController;

  List<String> _photos = [];

  // Lifestyle options
  String? _selectedPet;
  String? _selectedDrinking;
  String? _selectedSmoking;
  String? _selectedWorkout;
  String? _selectedDiet;
  String? _selectedSleep;
  String? _selectedSocialMedia;

  // Additional details
  List<String> _askMeAbout = [];
  List<String> _interests = [];

  // Section keys for scrolling
  final GlobalKey _photosSectionKey = GlobalKey();
  final GlobalKey _bioSectionKey = GlobalKey();
  final GlobalKey _professionSectionKey = GlobalKey();
  final GlobalKey _interestsSectionKey = GlobalKey();

  // Expanded states for each section - ALL COLLAPSED BY DEFAULT
  bool _basicInfoExpanded = false;
  bool _photosExpanded = false;
  bool _lifestyleExpanded = false;
  bool _educationExpanded = false;
  bool _interestsExpanded = false;
  bool _professionExpanded = false;

  final List<String> _petOptions = ['Dog', 'Cat', 'Reptile', 'Amphibian', 'Bird', 'Fish', 'Don\'t have, but love', 'Other', 'Turtle', 'Hamster', 'Rabbit', 'Pet-free', 'All the pets', 'Want a pet', 'Allergic to pets'];
  final List<String> _drinkingOptions = ['Not for me', 'Newly teetotal', 'Sober curious', 'On special occasions', 'Socially, at the weekend', 'Most nights'];
  final List<String> _smokingOptions = ['Social smoker', 'Smoker when drinking', 'Non-smoker', 'Smoker', 'Trying to quit'];
  final List<String> _workoutOptions = ['Never', 'Rarely', 'Sometimes', 'Often', 'Everyday'];
  final List<String> _dietOptions = ['Vegetarian', 'Vegan', 'Pescatarian', 'Keto', 'Gluten-free', 'No restrictions', 'Other'];
  final List<String> _sleepOptions = ['Early bird', 'Night owl', 'Flexible', 'Insomniac'];
  final List<String> _socialMediaOptions = ['Instagram', 'Twitter', 'Facebook', 'TikTok', 'Snapchat', 'LinkedIn', 'None'];
  final List<String> _askMeAboutOptions = ['Travel stories', 'Book recommendations', 'Music taste', 'Career advice', 'Fitness tips', 'Food preferences', 'Life goals'];
  final List<String> _interestOptions = ['Music', 'Travel', 'Sports', 'Art', 'Technology', 'Food', 'Fitness', 'Reading', 'Gaming', 'Photography'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _ageController = TextEditingController(text: widget.user.age.toString());
    _bioController = TextEditingController(text: widget.user.bio ?? '');
    _professionController = TextEditingController(text: widget.user.profession ?? '');
    _companyController = TextEditingController(text: widget.user.company ?? '');
    _educationController = TextEditingController(text: widget.user.education ?? '');
    _locationController = TextEditingController(text: widget.user.location ?? '');
    _photos = List.from(widget.user.photos);
    _interests = List.from(widget.user.interests);

    // Auto-expand and scroll to specific section if provided
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSection();
    });
  }

  void _scrollToSection() {
    if (widget.scrollToSection != null) {
      GlobalKey? targetKey;
      bool shouldExpand = false;

      switch (widget.scrollToSection) {
        case 'photos':
          targetKey = _photosSectionKey;
          shouldExpand = true;
          setState(() => _photosExpanded = true);
          break;
        case 'bio':
          targetKey = _bioSectionKey;
          shouldExpand = true;
          setState(() => _interestsExpanded = true);
          break;
        case 'profession':
          targetKey = _professionSectionKey;
          shouldExpand = true;
          setState(() => _professionExpanded = true);
          break;
        case 'interests':
          targetKey = _interestsSectionKey;
          shouldExpand = true;
          setState(() => _interestsExpanded = true);
          break;
      }

      if (targetKey != null && shouldExpand) {
        final context = targetKey.currentContext;
        if (context != null) {
          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _bioController.dispose();
    _professionController.dispose();
    _companyController.dispose();
    _educationController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // Multiple photo selection
  Future<void> _pickMultiplePhotos() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile>? images = await picker.pickMultiImage(
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 85,
    );

    if (images != null && images.isNotEmpty) {
      _addMultipleImages(images);
    }
  }

  void _addMultipleImages(List<XFile> images) {
    int availableSlots = 10 - _photos.length;

    if (availableSlots <= 0) {
      _showMaxPhotosAlert();
      return;
    }

    int imagesToAdd = images.length;
    if (imagesToAdd > availableSlots) {
      imagesToAdd = availableSlots;
      _showPhotosLimitWarning(images.length, availableSlots);
    }

    setState(() {
      for (int i = 0; i < imagesToAdd; i++) {
        _photos.add(images[i].path);
      }
    });

    // Immediately update the provider to reflect changes
    _updateUserProfile();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$imagesToAdd photo(s) added successfully!'),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showMaxPhotosAlert() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Maximum Photos Reached'),
        content: const Text('You can only upload up to 10 photos. Please remove some photos before adding new ones.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPhotosLimitWarning(int selectedCount, int addedCount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Photos Limit'),
        content: Text('You selected $selectedCount photos but only $addedCount were added due to the 10-photo limit.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _removePhoto(int index) {
    setState(() {
      _photos.removeAt(index);
    });

    // Immediately update the provider to reflect changes
    _updateUserProfile();
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (_interests.contains(interest)) {
        _interests.remove(interest);
      } else {
        _interests.add(interest);
      }
    });
  }

  void _toggleAskMeAbout(String topic) {
    setState(() {
      if (_askMeAbout.contains(topic)) {
        _askMeAbout.remove(topic);
      } else {
        _askMeAbout.add(topic);
      }
    });
  }

  // Update user profile immediately when photos change
  void _updateUserProfile() {
    final updatedUser = widget.user.copyWith(
      name: _nameController.text,
      age: int.tryParse(_ageController.text) ?? widget.user.age,
      bio: _bioController.text.isEmpty ? null : _bioController.text,
      photos: _photos,
      profession: _professionController.text.isEmpty ? null : _professionController.text,
      company: _companyController.text.isEmpty ? null : _companyController.text,
      education: _educationController.text.isEmpty ? null : _educationController.text,
      location: _locationController.text.isEmpty ? null : _locationController.text,
      interests: _interests,
    );

    ref.read(currentUserProvider.notifier).state = updatedUser;
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      _updateUserProfile();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _showProfilePreview() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProfilePreviewWidget(
        user: widget.user.copyWith(
          name: _nameController.text,
          age: int.tryParse(_ageController.text) ?? widget.user.age,
          bio: _bioController.text.isEmpty ? null : _bioController.text,
          photos: _photos,
          profession: _professionController.text.isEmpty ? null : _professionController.text,
          company: _companyController.text.isEmpty ? null : _companyController.text,
          education: _educationController.text.isEmpty ? null : _educationController.text,
          location: _locationController.text.isEmpty ? null : _locationController.text,
          interests: _interests,
          isVerified: true,
        ),
      ),
    );
  }

  double _calculateCompletion() {
    int completedFields = 0;
    int totalFields = 15;

    if (_nameController.text.isNotEmpty) completedFields++;
    if (_ageController.text.isNotEmpty) completedFields++;
    if (_bioController.text.isNotEmpty) completedFields++;
    if (_professionController.text.isNotEmpty) completedFields++;
    if (_companyController.text.isNotEmpty) completedFields++;
    if (_educationController.text.isNotEmpty) completedFields++;
    if (_photos.isNotEmpty) completedFields++;
    if (_selectedPet != null) completedFields++;
    if (_selectedDrinking != null) completedFields++;
    if (_selectedSmoking != null) completedFields++;
    if (_selectedWorkout != null) completedFields++;
    if (_selectedDiet != null) completedFields++;
    if (_interests.isNotEmpty) completedFields++;
    if (_askMeAbout.isNotEmpty) completedFields++;
    if (_educationController.text.isNotEmpty) completedFields++;

    return completedFields / totalFields;
  }

  Widget _buildExpandableSection({
    required String title,
    required bool isExpanded,
    required VoidCallback onToggle,
    required List<Widget> children,
    String? subtitle,
    IconData? icon,
    Color? color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: ExpansionTile(
        key: Key(title),
        initiallyExpanded: isExpanded,
        onExpansionChanged: (expanded) => onToggle(),
        leading: icon != null ? Icon(icon, color: color) : null,
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: subtitle != null ? Text(
          subtitle,
          style: const TextStyle(fontSize: 12),
        ) : null,
        trailing: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            shape: BoxShape.circle,
          ),
          child: Icon(
            isExpanded ? Icons.expand_less : Icons.expand_more,
            size: 20,
            color: Colors.grey[600],
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completionPercentage = _calculateCompletion();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveProfile,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildCompletionIndicator(completionPercentage),
              const SizedBox(height: 20),

              // Photos Section with key
              Container(
                key: _photosSectionKey,
                child: _buildExpandableSection(
                  title: 'Your Photos',
                  subtitle: '${_photos.length}/10 photos • Select multiple photos at once',
                  isExpanded: _photosExpanded,
                  onToggle: () => setState(() => _photosExpanded = !_photosExpanded),
                  icon: Icons.photo_library,
                  color: Colors.purple,
                  children: [
                    _buildPhotosSection(),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Basic Information Section
              _buildExpandableSection(
                title: 'Basic Information',
                isExpanded: _basicInfoExpanded,
                onToggle: () => setState(() => _basicInfoExpanded = !_basicInfoExpanded),
                icon: Icons.person,
                color: Colors.blue,
                children: [
                  _buildPersonalInfoSection(),
                ],
              ),

              const SizedBox(height: 20),

              // Lifestyle Section
              _buildExpandableSection(
                title: 'Lifestyle',
                subtitle: 'Pets, drinking, smoking, workout, diet, sleep habits',
                isExpanded: _lifestyleExpanded,
                onToggle: () => setState(() => _lifestyleExpanded = !_lifestyleExpanded),
                icon: Icons.favorite,
                color: Colors.pink,
                children: [
                  _buildLifestyleQuestion(
                    'Do you have any pets?',
                    _selectedPet,
                    _petOptions,
                        (value) => setState(() => _selectedPet = value),
                  ),
                  _buildLifestyleQuestion(
                    'How often do you drink?',
                    _selectedDrinking,
                    _drinkingOptions,
                        (value) => setState(() => _selectedDrinking = value),
                  ),
                  _buildLifestyleQuestion(
                    'How often do you smoke?',
                    _selectedSmoking,
                    _smokingOptions,
                        (value) => setState(() => _selectedSmoking = value),
                  ),
                  _buildLifestyleQuestion(
                    'Workout frequency',
                    _selectedWorkout,
                    _workoutOptions,
                        (value) => setState(() => _selectedWorkout = value),
                  ),
                  _buildLifestyleQuestion(
                    'Dietary preference',
                    _selectedDiet,
                    _dietOptions,
                        (value) => setState(() => _selectedDiet = value),
                  ),
                  _buildLifestyleQuestion(
                    'Sleeping habits',
                    _selectedSleep,
                    _sleepOptions,
                        (value) => setState(() => _selectedSleep = value),
                  ),
                  _buildLifestyleQuestion(
                    'Social media',
                    _selectedSocialMedia,
                    _socialMediaOptions,
                        (value) => setState(() => _selectedSocialMedia = value),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Education Section
              _buildExpandableSection(
                title: 'Education',
                subtitle: 'College/University information',
                isExpanded: _educationExpanded,
                onToggle: () => setState(() => _educationExpanded = !_educationExpanded),
                icon: Icons.school,
                color: Colors.green,
                children: [
                  _buildEducationSection(),
                ],
              ),

              const SizedBox(height: 20),

              // Interests Section with key
              Container(
                key: _interestsSectionKey,
                child: _buildExpandableSection(
                  title: 'Interests & More',
                  subtitle: 'Hobbies, topics to discuss, biography',
                  isExpanded: _interestsExpanded,
                  onToggle: () => setState(() => _interestsExpanded = !_interestsExpanded),
                  icon: Icons.interests,
                  color: Colors.orange,
                  children: [
                    _buildInterestsSection(),
                    const SizedBox(height: 16),
                    _buildAskMeAboutSection(),
                    const SizedBox(height: 16),
                    _buildBiographySection(),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Profession Section with key
              Container(
                key: _professionSectionKey,
                child: _buildExpandableSection(
                  title: 'Profession',
                  subtitle: 'Job title and company',
                  isExpanded: _professionExpanded,
                  onToggle: () => setState(() => _professionExpanded = !_professionExpanded),
                  icon: Icons.work,
                  color: Colors.purple,
                  children: [
                    _buildProfessionSection(),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              _buildSaveButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionIndicator(double percentage) {
    return Container(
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
          Row(
            children: [
              Text(
                'Profile ${(percentage * 100).round()}% complete',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _showProfilePreview,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.purple[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.remove_red_eye, size: 14, color: Colors.purple),
                      SizedBox(width: 4),
                      Text(
                        'Preview',
                        style: TextStyle(
                          color: Colors.purple,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.purple),
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete your profile to improve AI matching',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Add Photos Button
        GestureDetector(
          onTap: _photos.length >= 10 ? _showMaxPhotosAlert : _showImageSourceDialog,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.add_photo_alternate,
                  size: 40,
                  color: _photos.length >= 10 ? Colors.grey : Colors.purple,
                ),
                const SizedBox(height: 8),
                Text(
                  _photos.length >= 10 ? 'Maximum 10 Photos Reached' : 'Add Photos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _photos.length >= 10 ? Colors.grey : Colors.purple,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _photos.length >= 10
                      ? 'Remove some photos to add new ones'
                      : 'Camera or Gallery • Maximum 10 photos allowed',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Photos Grid
        if (_photos.isNotEmpty) ...[
          const Text(
            'Your Photos:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.8,
            ),
            itemCount: _photos.length,
            itemBuilder: (context, index) {
              return _buildPhotoItem(index, _photos[index]);
            },
          ),
          const SizedBox(height: 8),
          Text(
            '${_photos.length}/10 photos',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
                child: const Text(
                  'Add Photo',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Camera option
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, color: Colors.blue),
                ),
                title: const Text('Take Photo'),
                subtitle: const Text('Use your camera to capture a new photo'),
                onTap: () {
                  Navigator.pop(context);
                  _captureImageFromCamera();
                },
              ),

              // Gallery option
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.photo_library, color: Colors.green),
                ),
                title: const Text('Choose from Gallery'),
                subtitle: const Text('Select multiple photos from your gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickMultiplePhotos();
                },
              ),

              // Cancel option
              Container(
                margin: const EdgeInsets.all(8),
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey,
                    side: BorderSide(color: Colors.grey[300]!),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _captureImageFromCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.rear,
    );

    if (image != null) {
      _addSingleImage(image.path, 'camera');
    }
  }

  void _addSingleImage(String imagePath, String source) {
    if (_photos.length >= 10) {
      _showMaxPhotosAlert();
      return;
    }

    setState(() {
      _photos.add(imagePath);
    });

    // Immediately update the provider
    _updateUserProfile();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Photo added from $source!'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildPhotoItem(int index, String imagePath) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: imagePath.startsWith('http')
                ? DecorationImage(
              image: NetworkImage(imagePath),
              fit: BoxFit.cover,
            )
                : DecorationImage(
              image: FileImage(File(imagePath)),
              fit: BoxFit.cover,
            ),
          ),
        ),

        if (index == 0)
          Positioned(
            top: 4,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, size: 10, color: Colors.white),
                  SizedBox(width: 2),
                  Text(
                    'Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () => _removePhoto(index),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),

        Positioned(
          bottom: 4,
          left: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLifestyleQuestion(String question, String? selectedValue, List<String> options, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            question,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: options.map((option) {
            final isSelected = selectedValue == option;
            return ChoiceChip(
              label: Text(
                option,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? Colors.white : Colors.grey[700],
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                onChanged(selected ? option : null);
              },
              backgroundColor: Colors.grey[100],
              selectedColor: Colors.purple,
              labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildPersonalInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your name';
            }
            return null;
          },
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _ageController,
          decoration: const InputDecoration(
            labelText: 'Age',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _locationController,
          decoration: const InputDecoration(
            labelText: 'Location',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildEducationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _educationController,
          decoration: const InputDecoration(
            labelText: 'College/University',
            border: OutlineInputBorder(),
            suffixIcon: Icon(Icons.school),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '+5% match boost',
          style: TextStyle(
            fontSize: 12,
            color: Colors.green[600],
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildInterestsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Interests',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _interestOptions.map((interest) {
            final isSelected = _interests.contains(interest);
            return ChoiceChip(
              label: Text(
                interest,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? Colors.white : Colors.grey[700],
                ),
              ),
              selected: isSelected,
              onSelected: (selected) => _toggleInterest(interest),
              backgroundColor: Colors.grey[100],
              selectedColor: Colors.blue,
              labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAskMeAboutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ask Me About',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _askMeAboutOptions.map((topic) {
            final isSelected = _askMeAbout.contains(topic);
            return ChoiceChip(
              label: Text(
                topic,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? Colors.white : Colors.grey[700],
                ),
              ),
              selected: isSelected,
              onSelected: (selected) => _toggleAskMeAbout(topic),
              backgroundColor: Colors.grey[100],
              selectedColor: Colors.green,
              labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBiographySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Biography',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _bioController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Tell others about yourself...',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildProfessionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _professionController,
          decoration: const InputDecoration(
            labelText: 'Job Title',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _companyController,
          decoration: const InputDecoration(
            labelText: 'Company',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.purple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Save Profile',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}