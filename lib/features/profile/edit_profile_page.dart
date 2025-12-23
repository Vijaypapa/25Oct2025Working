import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/models/user_profile.dart';
import '../../core/providers.dart';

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
        ));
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
  late TextEditingController _heightController;
  late TextEditingController _universityController;
  late TextEditingController _fieldOfStudyController;
  late TextEditingController _industryController;
  late TextEditingController _hometownController;
  late TextEditingController _genderController;
  late TextEditingController _customPronounController;

  List<String> _photos = [];

  // About Me Prompts
  Map<String, String> _aboutMePrompts = {
    'perfect_love_story': '',
    'cherished_feeling': '',
    'romantic_gesture': '',
    'love_language_emojis': '',
    'future_together': '',
    'spirit_animal': '',
    'friend_group_role': '',
    'world_color': '',
    'signature_dance': '',
    'spontaneous_thing': '',
    'self_care_sunday': '',
    'good_mood_song': '',
    'binge_watching': '',
    'ideal_friday': '',
    'heart_happy': '',
    'embarrassing_moment': '',
    'weird_talent': '',
    'judge_you_if': '',
    'grown_up_quirk': '',
    'guilty_pleasure': '',
  };

  // Passions & Interests
  List<String> _selectedInterests = [];

  // Relationship Goals
  String? _selectedRelationshipGoal;

  // Pronouns
  String? _selectedPronoun;
  bool _customPronoun = false;

  // Basic Info
  String? _selectedRelationshipType;

  // Languages
  List<String> _selectedLanguages = [];

  // Personality & Lifestyle
  String? _selectedZodiac;
  String? _selectedEducationLevel;
  String? _selectedFamilyPlans;
  String? _selectedPersonalityType;
  String? _selectedCommunicationStyle;
  String? _selectedLoveLanguage;

  // Lifestyle
  String? _selectedPet;
  String? _selectedDrinking;
  String? _selectedSmoking;
  String? _selectedWorkout;
  String? _selectedDiet;
  String? _selectedSocialMedia;
  String? _selectedSleep;

  // Quick Facts
  String? _selectedWeekendActivity;
  String? _selectedPhoneHabit;

  // Sexual Orientation
  List<String> _selectedOrientations = [];

  // Expanded states
  bool _photosExpanded = false;
  bool _aboutMeExpanded = false;
  bool _passionsExpanded = false;
  bool _relationshipGoalsExpanded = false;
  bool _basicInfoExpanded = false;
  bool _personalityExpanded = false;
  bool _lifestyleExpanded = false;
  bool _quickFactsExpanded = false;
  bool _careerExpanded = false;
  bool _identityExpanded = false;

  // Options
  final List<String> _relationshipGoalOptions = [
    '💍 Long-term partner',
    '💑 Long-term, open to short',
    '💞 Short-term, open to long',
    '🎉 Short-term fun',
    '👥 New friends',
    '🤔 Still figuring it out'
  ];

  final List<String> _pronounOptions = [
    'She/Her',
    'He/Him',
    'They/Them',
    'Xe/Xem',
    'Fae/Faer',
    'E/Em',
    'Ze/Hir'
  ];

  final List<String> _relationshipTypeOptions = [
    '💑 Monogamy',
    '💕 Ethical non-monogamy',
    '❤️ Polyamory',
    '🔍 Open to exploring'
  ];

  final List<String> _languageOptions = [
    'English', 'Spanish', 'French', 'German', 'Mandarin', 'Hindi',
    'Arabic', 'Japanese', 'Portuguese', 'Russian', 'Italian', 'Korean',
    'Turkish', 'Dutch', 'Polish', 'Ukrainian', 'Greek', 'Hebrew',
    'Swedish', 'Norwegian', 'Danish', 'Finnish', 'Czech', 'Hungarian'
  ];

  final List<String> _zodiacOptions = [
    '♑ Capricorn', '♒ Aquarius', '♓ Pisces', '♈ Aries', '♉ Taurus',
    '♊ Gemini', '♋ Cancer', '♌ Leo', '♍ Virgo', '♎ Libra', '♏ Scorpio', '♐ Sagittarius'
  ];

  final List<String> _educationLevelOptions = [
    '🎓 Bachelor degree', '🏫 At university', '📚 High school', '🎓 PhD',
    '💼 Graduate programme', '🎓 Master degree', '🔧 Trade school'
  ];

  final List<String> _familyPlansOptions = [
    '👶 Want children', '❌ Don\'t want children',
    '👨‍👩‍👧‍👦 Have children, want more', '👨‍👩‍👧‍👦 Have children, don\'t want more',
    '🤔 Not sure yet'
  ];

  final List<String> _personalityTypeOptions = [
    '🧠 INTJ - The Architect', '💭 INTP - The Thinker', '👔 ENTJ - The Commander',
    '💡 ENTP - The Debater', '🌟 INFJ - The Advocate', '💫 INFP - The Mediator',
    '🤝 ENFJ - The Protagonist', '🎉 ENFP - The Campaigner', '📊 ISTJ - The Logistician',
    '🛡️ ISFJ - The Defender', '🏢 ESTJ - The Executive', '🏠 ESFJ - The Consul',
    '🛠️ ISTP - The Virtuoso', '🎨 ISFP - The Adventurer', '🎯 ESTP - The Entrepreneur',
    '🎭 ESFP - The Entertainer'
  ];

  final List<String> _communicationStyleOptions = [
    '💬 All-day texter', '📱 Big time texter', '📞 Phone caller', '📹 Video chatter',
    '🐌 Slow responder', '❌ Bad texter', '👥 Better in person'
  ];

  final List<String> _loveLanguageOptions = [
    '💝 Thoughtful gestures', '🎁 Presents', '✋ Physical touch',
    '💕 Compliments', '⏰ Quality time'
  ];

  final List<String> _petOptions = [
    '🐶 Dog lover', '🐱 Cat lover', '🦎 Reptile owner', '🐸 Amphibian fan',
    '🐦 Bird owner', '🐠 Fish keeper', '❤️ Don\'t have but love', '🐹 Other pets',
    '🐢 Turtle owner', '🐹 Hamster fan', '🐰 Rabbit owner', '🚫 Pet-free',
    '🐾 All the pets', '💭 Want a pet', '🤧 Allergic to pets'
  ];

  final List<String> _drinkingOptions = [
    '🚫 Not for me', '💧 Newly teetotal', '🧐 Sober curious', '🎉 Special occasions',
    '🍻 Weekend social', '🍷 Most nights'
  ];

  final List<String> _smokingOptions = [
    '🎉 Social smoker', '🍻 Smoker when drinking', '🚭 Non-smoker',
    '🚬 Smoker', '🛑 Trying to quit'
  ];

  final List<String> _workoutOptions = [
    '💪 Every day', '🏃‍♀️ Often', '🏋️ Sometimes', '🛌 Never'
  ];

  final List<String> _dietOptions = [
    '🌱 Vegan', '🥬 Vegetarian', '🐟 Pescatarian', '✡️ Kosher', '☪️ Halal',
    '🥩 Carnivore', '🍖 Omnivore', '🍽️ Other'
  ];

  final List<String> _socialMediaOptions = [
    '📱 Influencer status', '💬 Socially active', '🌲 Off the grid', '👀 Passive scroller'
  ];

  final List<String> _sleepOptions = [
    '🌅 Early bird', '🌙 Night owl', '🔄 It varies'
  ];

  final List<String> _weekendActivityOptions = [
    '🔋 Recharging', '🎉 Socializing', '🏠 Home time', '🌍 Adventures'
  ];

  final List<String> _phoneHabitOptions = [
    '⚡ Quick replier', '🐌 Forget to reply', '📵 Digital detox', '💬 Chatty texter'
  ];

  final List<String> _orientationOptions = [
    'Straight', 'Gay', 'Lesbian', 'Bisexual', 'Pansexual', 'Asexual',
    'Demisexual', 'Queer', 'Questioning'
  ];

  // All interests categorized
  final Map<String, List<String>> _interestCategories = {
    'Arts & Creativity': [
      '✍️ Writing & Poetry', '👟 Sneaker Culture', '🖼️ Digital Art', '📸 Photography',
      '🎭 Theater & Drama', '👗 Vintage Fashion', '💰 Investing & Finance', '🎤 Singing & Vocals',
      '🌐 Language Exchange', '📖 Literature', '🎨 Painting & Drawing', '🔄 Upcycling Crafts',
      '🚀 Entrepreneurship', '🎶 Acapella Groups', '🎹 Musical Instruments', '✍️ Songwriting',
      '💃 Dancing', '🌍 Cultural Exchange', '🏠 Real Estate', '✏️ Sketching', '📝 Blogging',
      '👔 Fashion Design', '🔨 DIY Projects'
    ],
    'Fandom Worlds': [
      '📺 90s Nostalgia', '🎪 Comic Conventions', '⚡ Harry Potter Universe', '🏀 NBA Basketball',
      '⚾ MLB Baseball', '🐉 Dungeons & Dragons', '📖 Manga Series', '🦸 Marvel Universe', '🏰 Disney Magic'
    ],
    'Food & Drink Culture': [
      '🍜 Maggi Noodles', '🍚 Biryanis', '🍣 Sushi Making', '🍽️ Food Exploration',
      '🚶‍♀️ Food Tours', '🍹 Mocktail Mixing', '🍰 Sweet Treats', '🥞 Weekend Brunch',
      '🍓 Açaí Bowls', '🚥 Street Food', '🌱 Plant-Based Living', '🧋 Boba Tea',
      '🍸 Cocktail Crafting', '🍦 Ice Cream Tasting', '☕ Coffee Culture', '🍜 Pho Noodles',
      '🍷 Wine Tasting', '🍜 Ramen Bars', '🥘 Korean BBQ', '🍖 BBQ Grilling', '🍺 Craft Beer',
      '🫖 Tea Ceremonies'
    ],
    'Gaming Universe': [
      '🎲 Ludo Classics', '🎮 PlayStation Gaming', '🏆 E-Sports', '🎯 Fortnite Battles',
      '🎮 Xbox Universe', '⚔️ League of Legends', '🕹️ Nintendo Switch', '👻 Among Us',
      '🎮 Retro Atari', '🧩 Roblox World'
    ],
    'Social & Nightlife': [
      '🎪 Music Festivals', '😂 Stand-up Comedy', '🚪 Escape Rooms', '🍸 Cocktail Bars',
      '🛍️ Thrifting Finds', '🏛️ Museum Hopping', '💃 Rave Culture', '🎬 Drive-in Movies',
      '🎭 Musical Theater', '☕ Cafe Crawls', '🐠 Aquarium Visits', '🕺 Nightclubbing',
      '🖼️ Art Exhibitions', '🛒 Shopping Sprees', '🚗 Car Meets', '❓ Pub Quizzes',
      '🍻 Happy Hours', '🎤 Karaoke Nights', '🏠 House Parties', '🎭 Theater Shows',
      '💨 Shisha Lounges', '🛼 Roller Skating', '🎵 Live Music', '🍻 Bar Hopping',
      '🎳 Bowling Nights', '🏍️ Motorcycle Rides', '🎉 Party Life', '🌃 Nightlife',
      '🖼️ Art Galleries', '🎬 Film Festivals', '🍺 Local Pubs', '🎵 Concert Going',
      '🏘️ Town Festivals'
    ],
    'Music Genres': [
      '💃 Bhangra Beats', '🌟 K-Pop World', '✝️ Gospel Music', '🎸 Band Culture',
      '🤘 Rock Music', '🎵 Soul Sounds', '🎤 Pop Hits', '🎸 Punk Rock', '🎤 Rap Music',
      '🌾 Folk Music', '💃 Latin Rhythms', '🎵 Alternative Music', '🎛️ Techno Beats',
      '🎷 Jazz Clubs', '🏠 House Music', '⚡ EDM Scene', '🎶 R&B Vibes', '🎵 Indie Music',
      '🎭 Opera Nights', '🤘 Heavy Metal', '🕺 Funk Grooves', '💃 Reggaeton', '🤠 Country Music',
      '🎤 Hip Hop Culture', '🌸 J-Pop World', '⚡ Electronic Music', '🎵 Grime Scene',
      '🇬🇧 90s Britpop', '🎵 Trap Music'
    ],
    'Outdoor Adventures': [
      '🚗 Road Trips', '🚣 Rowing', '🤿 Diving', '🚤 Jet Skiing', '🚶‍♀️ Walking Tours',
      '🌳 Nature Walks', '♨️ Hot Springs', '🐕 Dog Walking', '⛷️ Skiing', '🛶 Canoeing',
      '🏂 Snowboarding', '🛋️ Couchsurfing', '🤿 Free Diving', '✈️ Travel', '🏄 Paddle Boarding',
      '🏄 Surfing', '🏖️ Beach Bars', '🪂 Paragliding', '⛵ Sailing', '🥾 Hiking',
      '⛰️ Mountain Climbing', '🎣 Fishing', '⛺ Camping', '🌲 Outdoor Life', '🧺 Picnicking'
    ],
    'Digital & Content': [
      '📱 Instagram', '🐦 X (Twitter)', '🎵 SoundCloud', '📌 Pinterest', '🎧 Spotify',
      '📱 Social Media', '🎥 Vlogging', '🎬 YouTube', '🕶️ Virtual Reality', '😂 Memes',
      '🌐 Metaverse', '🎙️ Podcasts', '📱 TikTok', '🎮 Twitch', '📺 Netflix'
    ],
    'Sports & Fitness': [
      '💪 Freeletics', '🏏 Cricket', '🏒 Ice Hockey', '🎯 Sports Shooting', '🏃‍♀️ Athletics',
      '⚽ Sports Fan', '🚶‍♀️ Walking', '🏖️ Beach Sports', '🏋️ Fitness Classes', '⛸️ Skating',
      '🏉 Rugby', '🥊 Boxing', '🏸 Badminton', '🧘 Pilates', '📣 Cheerleading',
      '💃 Pole Dancing', '🏎️ Car Racing', '🏍️ Motor Sports', '🏃‍♀️ Jogging', '⚽ Football',
      '🎾 Tennis', '🛹 Skateboarding', '🤸 Gymnastics', '🏑 Hockey', '🏀 Basketball',
      '🏃‍♀️ Running', '🏋️ Gym Life', '🏋️ Weightlifting', '🤼 Wrestling', '🏃‍♀️ Marathon',
      '🥋 Martial Arts', '🏐 Volleyball', '🏓 Paddle Sports', '🐎 Equestrian', '⚽ Soccer',
      '⚾ Baseball', '🏹 Archery', '💪 Crossfit', '🧗 Climbing', '🚴 Cycling', '🏊 Swimming',
      '🏓 Table Tennis', '💪 Working Out'
    ],
    'Home & Relaxation': [
      '📚 Reading', '📺 Binge-Watching', '🏠 Home Workouts', '❓ Trivia Games', '🍳 Cooking',
      '🎮 Online Gaming', '🛒 Online Shopping', '🌿 Gardening', '🎲 Board Games', '🍪 Baking'
    ],
    'Entertainment': [
      '💥 Action Movies', '🎬 Animated Films', '🕵️ Crime Shows', '🎭 Drama Series',
      '🧙 Fantasy Movies', '📹 Documentaries', '🎞️ Indie Films', '📺 Reality TV',
      '💕 Rom-Coms', '🏈 Sports Shows', '😱 Thriller Films', '🇰🇷 K-Dramas', '👻 Horror Movies',
      '🇮🇳 Bollywood', '🎥 Movie Buff', '🚀 Sci-Fi', '🇯🇵 Anime', '😄 Comedy'
    ],
    'Values & Beliefs': [
      '✊ Activism', '🧠 Mental Health', '🗳️ Voter Rights', '🌍 Climate Change',
      '🏳️‍🌈 LGBTQIA+ Rights', '♀️ Feminism', '✊️ Black Lives Matter', '🤝 Inclusivity',
      '🌐 Human Rights', '📈 Social Development', '🤲 Volunteering', '🌱 Environmentalism',
      '☮️ World Peace', '🏳️‍🌈 Pride', '👦 Youth Empowerment', '⚖️ Equality', '🏛️ Politics',
      '♿ Disability Rights'
    ],
    'Wellness & Self-Care': [
      '💖 Self Love', '🆕 Trying New Things', '🔮 Tarot Cards', '💆 Spa Days', '🛁 Self Care',
      '📈 Self Development', '🧘 Meditation', '✨ Skincare', '💄 Makeup Art', '♈ Astrology',
      '🧠 Mindfulness', '🧖 Sauna Sessions', '🏃 Active Lifestyle', '🧘 Yoga Practice'
    ],
  };

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSection();
    });
  }

  void _initializeControllers() {
    _nameController = TextEditingController(text: widget.user.name);
    _ageController = TextEditingController(text: widget.user.age.toString());
    _bioController = TextEditingController(text: widget.user.bio ?? '');
    _professionController = TextEditingController(text: widget.user.profession ?? '');
    _companyController = TextEditingController(text: widget.user.company ?? '');
    _educationController = TextEditingController(text: widget.user.education ?? '');
    _locationController = TextEditingController(text: widget.user.location ?? '');
    _heightController = TextEditingController();
    _universityController = TextEditingController();
    _fieldOfStudyController = TextEditingController();
    _industryController = TextEditingController();
    _hometownController = TextEditingController();
    _genderController = TextEditingController();
    _customPronounController = TextEditingController();

    _photos = List.from(widget.user.photos);
    _selectedInterests = List.from(widget.user.interests);
  }

  void _scrollToSection() {
    // Implementation for scrolling to specific sections
  }

  @override
  void dispose() {
    // Dispose all controllers
    _nameController.dispose();
    _ageController.dispose();
    _bioController.dispose();
    _professionController.dispose();
    _companyController.dispose();
    _educationController.dispose();
    _locationController.dispose();
    _heightController.dispose();
    _universityController.dispose();
    _fieldOfStudyController.dispose();
    _industryController.dispose();
    _hometownController.dispose();
    _genderController.dispose();
    _customPronounController.dispose();
    super.dispose();
  }

  // Photo methods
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
    _updateUserProfile();
  }

  void _showMaxPhotosAlert() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Maximum Photos Reached'),
        content: const Text('You can only upload up to 10 photos. Please remove some photos before adding new ones.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  void _showPhotosLimitWarning(int selectedCount, int addedCount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Photos Limit'),
        content: Text('You selected $selectedCount photos but only $addedCount were added due to the 10-photo limit.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  void _removePhoto(int index) {
    setState(() => _photos.removeAt(index));
    _updateUserProfile();
  }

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
      interests: _selectedInterests,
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
          interests: _selectedInterests,
          isVerified: true,
        ),
      ),
    );
  }

  double _calculateCompletion() {
    int completedFields = 0;
    int totalFields = 25;

    // Basic fields
    if (_nameController.text.isNotEmpty) completedFields++;
    if (_ageController.text.isNotEmpty) completedFields++;
    if (_bioController.text.isNotEmpty) completedFields++;
    if (_photos.isNotEmpty) completedFields++;

    // New fields
    if (_aboutMePrompts.values.any((value) => value.isNotEmpty)) completedFields++;
    if (_selectedInterests.isNotEmpty) completedFields++;
    if (_selectedRelationshipGoal != null) completedFields++;
    if (_selectedPronoun != null || _customPronounController.text.isNotEmpty) completedFields++;
    if (_heightController.text.isNotEmpty) completedFields++;
    if (_selectedRelationshipType != null) completedFields++;
    if (_selectedLanguages.isNotEmpty) completedFields++;
    if (_selectedZodiac != null) completedFields++;
    if (_selectedEducationLevel != null) completedFields++;
    if (_selectedFamilyPlans != null) completedFields++;
    if (_selectedPersonalityType != null) completedFields++;
    if (_selectedCommunicationStyle != null) completedFields++;
    if (_selectedLoveLanguage != null) completedFields++;
    if (_selectedPet != null) completedFields++;
    if (_selectedDrinking != null) completedFields++;
    if (_selectedSmoking != null) completedFields++;
    if (_selectedWorkout != null) completedFields++;
    if (_selectedDiet != null) completedFields++;
    if (_selectedSleep != null) completedFields++;
    if (_selectedWeekendActivity != null) completedFields++;
    if (_selectedPhoneHabit != null) completedFields++;
    if (_selectedOrientations.isNotEmpty) completedFields++;
    if (_genderController.text.isNotEmpty) completedFields++;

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
      child: Column(
        children: [
          // Custom header instead of ExpansionTile
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: color),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),

          // Content area
          if (isExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey, width: 0.5),
                ),
              ),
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
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildCompletionIndicator(completionPercentage),
              const SizedBox(height: 20),

              // Photos Section
              _buildExpandableSection(
                title: 'Your Photos',
                subtitle: '${_photos.length}/10 photos • Select multiple photos at once',
                isExpanded: _photosExpanded,
                onToggle: () => setState(() => _photosExpanded = !_photosExpanded),
                icon: Icons.photo_library,
                color: Colors.purple,
                children: [_buildPhotosSection()],
              ),

              const SizedBox(height: 20),

              // About Me Prompts Section
              _buildExpandableSection(
                title: 'About Me Prompts',
                subtitle: 'Choose 3-5 prompts to show your personality',
                isExpanded: _aboutMeExpanded,
                onToggle: () => setState(() => _aboutMeExpanded = !_aboutMeExpanded),
                icon: Icons.psychology,
                color: Colors.orange,
                children: [_buildAboutMePromptsSection()],
              ),

              const SizedBox(height: 20),

              // Passions & Interests Section
              _buildExpandableSection(
                title: 'Passions & Interests',
                subtitle: 'Select up to 13 interests that define you',
                isExpanded: _passionsExpanded,
                onToggle: () => setState(() => _passionsExpanded = !_passionsExpanded),
                icon: Icons.favorite,
                color: Colors.red,
                children: [_buildInterestsSection()],
              ),

              const SizedBox(height: 20),

              // Relationship Goals Section
              _buildExpandableSection(
                title: 'Relationship Goals',
                subtitle: 'What are you looking for?',
                isExpanded: _relationshipGoalsExpanded,
                onToggle: () => setState(() => _relationshipGoalsExpanded = !_relationshipGoalsExpanded),
                icon: Icons.favorite_border,
                color: Colors.pink,
                children: [_buildRelationshipGoalsSection()],
              ),

              const SizedBox(height: 20),

              // Basic Info Section
              _buildExpandableSection(
                title: 'Basic Information',
                subtitle: 'Height, pronouns, and relationship type',
                isExpanded: _basicInfoExpanded,
                onToggle: () => setState(() => _basicInfoExpanded = !_basicInfoExpanded),
                icon: Icons.person,
                color: Colors.blue,
                children: [_buildBasicInfoSection()],
              ),

              const SizedBox(height: 20),

              // Personality & Lifestyle Section
              _buildExpandableSection(
                title: 'Personality & Lifestyle',
                subtitle: 'Zodiac, education, family plans, and more',
                isExpanded: _personalityExpanded,
                onToggle: () => setState(() => _personalityExpanded = !_personalityExpanded),
                icon: Icons.psychology_outlined,
                color: Colors.deepPurple,
                children: [_buildPersonalitySection()],
              ),

              const SizedBox(height: 20),

              // Lifestyle Section
              _buildExpandableSection(
                title: 'Lifestyle',
                subtitle: 'Daily habits and preferences',
                isExpanded: _lifestyleExpanded,
                onToggle: () => setState(() => _lifestyleExpanded = !_lifestyleExpanded),
                icon: Icons.self_improvement,
                color: Colors.green,
                children: [_buildLifestyleSection()],
              ),

              const SizedBox(height: 20),

              // Quick Facts Section
              _buildExpandableSection(
                title: 'Quick Facts',
                subtitle: 'Weekend activities and phone habits',
                isExpanded: _quickFactsExpanded,
                onToggle: () => setState(() => _quickFactsExpanded = !_quickFactsExpanded),
                icon: Icons.lightbulb_outline,
                color: Colors.amber,
                children: [_buildQuickFactsSection()],
              ),

              const SizedBox(height: 20),

              // Career Section
              _buildExpandableSection(
                title: 'Career & Education',
                subtitle: 'Professional information',
                isExpanded: _careerExpanded,
                onToggle: () => setState(() => _careerExpanded = !_careerExpanded),
                icon: Icons.work,
                color: Colors.purple,
                children: [_buildCareerSection()],
              ),

              const SizedBox(height: 20),

              // Identity Section
              _buildExpandableSection(
                title: 'Identity',
                subtitle: 'Gender and sexual orientation',
                isExpanded: _identityExpanded,
                onToggle: () => setState(() => _identityExpanded = !_identityExpanded),
                icon: Icons.diversity_3,
                color: Colors.teal,
                children: [_buildIdentitySection()],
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

  Widget _buildAboutMePromptsSection() {
    final promptPairs = [
      {'key': 'perfect_love_story', 'prompt': '💘 "My perfect love story would start with..."'},
      {'key': 'cherished_feeling', 'prompt': '✨ "What makes me feel truly cherished is..."'},
      {'key': 'romantic_gesture', 'prompt': '💌 "The most romantic gesture I\'ve ever received..."'},
      {'key': 'love_language_emojis', 'prompt': '🌹 "My love language in 3 emojis:"'},
      {'key': 'future_together', 'prompt': '💞 "Our future together would look like..."'},
      {'key': 'spirit_animal', 'prompt': '🎯 "My spirit animal is ______ because..."'},
      {'key': 'friend_group_role', 'prompt': '🎭 "In my friend group, I\'m the ______ because..."'},
      {'key': 'world_color', 'prompt': '🎨 "Color my world with:"'},
      {'key': 'signature_dance', 'prompt': '🌟 "My signature dance move is..."'},
      {'key': 'spontaneous_thing', 'prompt': '🎪 "The most spontaneous thing I\'ve ever done..."'},
    ];

    return Column(
      children: [
        const Text(
          'Choose 3-5 prompts to answer and show your personality',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        ...promptPairs.take(5).map((pair) => _buildPromptField(
          key: pair['key']!,
          prompt: pair['prompt']!,
        )).toList(),
        const SizedBox(height: 16),
        Text(
          '${_aboutMePrompts.values.where((v) => v.isNotEmpty).length}/5 prompts answered',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildPromptField({required String key, required String prompt}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        onChanged: (value) => setState(() => _aboutMePrompts[key] = value),
        decoration: InputDecoration(
          labelText: prompt,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        maxLines: 2,
      ),
    );
  }

  Widget _buildInterestsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selected: ${_selectedInterests.length}/13 interests',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        ..._interestCategories.entries.map((category) => _buildInterestCategory(
          category: category.key,
          interests: category.value,
        )).toList(),
      ],
    );
  }

  Widget _buildInterestCategory({required String category, required List<String> interests}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            category,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: interests.map((interest) {
              final isSelected = _selectedInterests.contains(interest);
              return FilterChip(
                label: Text(interest),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected && _selectedInterests.length < 13) {
                      _selectedInterests.add(interest);
                    } else {
                      _selectedInterests.remove(interest);
                    }
                  });
                },
                selectedColor: Colors.blue.withOpacity(0.2),
                checkmarkColor: Colors.blue,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.blue : Colors.grey[700],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRelationshipGoalsSection() {
    return Column(
      children: _relationshipGoalOptions.map((goal) => _buildSelectionTile(
        title: goal,
        isSelected: _selectedRelationshipGoal == goal,
        onTap: () => setState(() => _selectedRelationshipGoal = goal),
      )).toList(),
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      children: [
        // Height
        TextFormField(
          controller: _heightController,
          decoration: const InputDecoration(
            labelText: 'Height',
            hintText: 'e.g., 175 cm or 5\'9"',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),

        // Pronouns
        const Text('Pronouns', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ..._pronounOptions.map((pronoun) => _buildSelectionTile(
          title: pronoun,
          isSelected: _selectedPronoun == pronoun && !_customPronoun,
          onTap: () => setState(() {
            _selectedPronoun = pronoun;
            _customPronoun = false;
          }),
        )).toList(),

        // Custom Pronoun
        _buildSelectionTile(
          title: 'Custom',
          isSelected: _customPronoun,
          onTap: () => setState(() => _customPronoun = true),
        ),
        if (_customPronoun) ...[
          const SizedBox(height: 8),
          TextFormField(
            controller: _customPronounController,
            decoration: const InputDecoration(
              labelText: 'Custom Pronouns',
              border: OutlineInputBorder(),
            ),
          ),
        ],

        const SizedBox(height: 16),

        // Relationship Type
        const Text('Relationship Type', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ..._relationshipTypeOptions.map((type) => _buildSelectionTile(
          title: type,
          isSelected: _selectedRelationshipType == type,
          onTap: () => setState(() => _selectedRelationshipType = type),
        )).toList(),

        const SizedBox(height: 16),

        // Languages
        const Text('Languages', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _languageOptions.take(12).map((language) => FilterChip(
            label: Text(language),
            selected: _selectedLanguages.contains(language),
            onSelected: (selected) {
              setState(() {
                if (selected && _selectedLanguages.length < 5) {
                  _selectedLanguages.add(language);
                } else {
                  _selectedLanguages.remove(language);
                }
              });
            },
          )).toList(),
        ),
        Text(
          '${_selectedLanguages.length}/5 languages selected',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildPersonalitySection() {
    return Column(
      children: [
        _buildDropdownSection('Zodiac Sign', _selectedZodiac, _zodiacOptions, (value) => setState(() => _selectedZodiac = value)),
        _buildDropdownSection('Education Level', _selectedEducationLevel, _educationLevelOptions, (value) => setState(() => _selectedEducationLevel = value)),
        _buildDropdownSection('Family Plans', _selectedFamilyPlans, _familyPlansOptions, (value) => setState(() => _selectedFamilyPlans = value)),
        _buildDropdownSection('Personality Type', _selectedPersonalityType, _personalityTypeOptions, (value) => setState(() => _selectedPersonalityType = value)),
        _buildDropdownSection('Communication Style', _selectedCommunicationStyle, _communicationStyleOptions, (value) => setState(() => _selectedCommunicationStyle = value)),
        _buildDropdownSection('Love Language', _selectedLoveLanguage, _loveLanguageOptions, (value) => setState(() => _selectedLoveLanguage = value)),
      ],
    );
  }

  Widget _buildLifestyleSection() {
    return Column(
      children: [
        _buildDropdownSection('Pets', _selectedPet, _petOptions, (value) => setState(() => _selectedPet = value)),
        _buildDropdownSection('Drinking Habits', _selectedDrinking, _drinkingOptions, (value) => setState(() => _selectedDrinking = value)),
        _buildDropdownSection('Smoking Habits', _selectedSmoking, _smokingOptions, (value) => setState(() => _selectedSmoking = value)),
        _buildDropdownSection('Exercise Routine', _selectedWorkout, _workoutOptions, (value) => setState(() => _selectedWorkout = value)),
        _buildDropdownSection('Dietary Preferences', _selectedDiet, _dietOptions, (value) => setState(() => _selectedDiet = value)),
        _buildDropdownSection('Social Media Activity', _selectedSocialMedia, _socialMediaOptions, (value) => setState(() => _selectedSocialMedia = value)),
        _buildDropdownSection('Sleeping Habits', _selectedSleep, _sleepOptions, (value) => setState(() => _selectedSleep = value)),
      ],
    );
  }

  Widget _buildQuickFactsSection() {
    return Column(
      children: [
        _buildDropdownSection('My Weekends Are For', _selectedWeekendActivity, _weekendActivityOptions, (value) => setState(() => _selectedWeekendActivity = value)),
        _buildDropdownSection('My Phone Habits', _selectedPhoneHabit, _phoneHabitOptions, (value) => setState(() => _selectedPhoneHabit = value)),
      ],
    );
  }

  Widget _buildCareerSection() {
    return Column(
      children: [
        TextFormField(
          controller: _universityController,
          decoration: const InputDecoration(
            labelText: 'University',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _fieldOfStudyController,
          decoration: const InputDecoration(
            labelText: 'Field of Study',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _professionController,
          decoration: const InputDecoration(
            labelText: 'Job Title',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _companyController,
          decoration: const InputDecoration(
            labelText: 'Company',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _industryController,
          decoration: const InputDecoration(
            labelText: 'Industry',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildIdentitySection() {
    return Column(
      children: [
        TextFormField(
          controller: _genderController,
          decoration: const InputDecoration(
            labelText: 'Gender',
            hintText: 'e.g., Woman, Man, Non-binary, Prefer to self-describe',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Sexual Orientation', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _orientationOptions.map((orientation) => FilterChip(
            label: Text(orientation),
            selected: _selectedOrientations.contains(orientation),
            onSelected: (selected) {
              setState(() {
                if (selected) {
                  _selectedOrientations.add(orientation);
                } else {
                  _selectedOrientations.remove(orientation);
                }
              });
            },
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildDropdownSection(String title, String? value, List<String> options, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: value,
            items: options.map((option) => DropdownMenuItem(value: option, child: Text(option))).toList(),
            onChanged: onChanged,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionTile({required String title, required bool isSelected, required VoidCallback onTap}) {
    return ListTile(
      title: Text(title),
      leading: Radio<bool>(
        value: true,
        groupValue: isSelected,
        onChanged: (bool? value) => onTap(),
      ),
      onTap: onTap,
    );
  }

  Widget _buildPhotosSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _photos.length >= 10 ? _showMaxPhotosAlert : _pickMultiplePhotos,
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
                      : 'Select multiple photos from gallery',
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

        if (_photos.isNotEmpty) ...[
          const Text(
            'Your Photos:',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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
            itemBuilder: (context, index) => _buildPhotoItem(index, _photos[index]),
          ),
          const SizedBox(height: 8),
          Text(
            '${_photos.length}/10 photos',
            style: TextStyle(fontSize: 12, color: Colors.grey[600], fontStyle: FontStyle.italic),
          ),
        ],
      ],
    );
  }

  Widget _buildPhotoItem(int index, String imagePath) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: imagePath.startsWith('http')
                ? DecorationImage(image: NetworkImage(imagePath), fit: BoxFit.cover)
                : DecorationImage(image: FileImage(File(imagePath)), fit: BoxFit.cover),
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
                  Text('Profile', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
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
              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletionIndicator(double percentage) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Profile ${(percentage * 100).round()}% complete',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                      Text('Preview', style: TextStyle(color: Colors.purple, fontSize: 12, fontWeight: FontWeight.bold)),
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
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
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