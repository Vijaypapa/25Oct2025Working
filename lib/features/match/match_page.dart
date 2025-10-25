import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../messages/chat_screen.dart';
import '../../core/models/user_profile.dart';
import '../../core/providers.dart';

class MatchPage extends ConsumerStatefulWidget {
  const MatchPage({super.key});

  @override
  ConsumerState<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends ConsumerState<MatchPage> {
  final List<AIMatchCategory> _aiCategories = [
    AIMatchCategory(
      title: 'The Main Character',
      subtitle: 'Main Character Energy\nAura Reader\nManifesting My Best Life',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.purple.shade400, Colors.pink.shade400],
      ),
      icon: Icons.auto_awesome,
      image: 'assets/images/main_character.jpg',
    ),
    AIMatchCategory(
      title: 'Craft & Conjure',
      subtitle: 'Pottery Hand Builder\nUpcycle Artist\nInk & Artistry\nAnalog Adventures',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.brown.shade600, Colors.orange.shade600],
      ),
      icon: Icons.brush,
      image: 'assets/images/craft.jpg',
    ),
    AIMatchCategory(
      title: 'The Open Road',
      subtitle: 'Road Trip Warrior\nWild Camper\nSummit Chaser\nTrail Seeker',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.green.shade600, Colors.blue.shade600],
      ),
      icon: Icons.directions_car,
      image: 'assets/images/open_road.jpg',
    ),
    AIMatchCategory(
      title: 'After Dark',
      subtitle: 'Night Owl\nBar Hopping\nLive Music Junkie\nKaraoke Star',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.indigo.shade900, Colors.purple.shade900],
      ),
      icon: Icons.nightlife,
      image: 'assets/images/after_dark.jpg',
    ),
    AIMatchCategory(
      title: 'Soul Care',
      subtitle: 'Breathwork Beginner\nSound Bath Seeker\nForest Bather\nGratitude Journaling',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.teal.shade400, Colors.blue.shade400],
      ),
      icon: Icons.self_improvement,
      image: 'assets/images/soul_care.jpg',
    ),
    AIMatchCategory(
      title: 'Peak Condition',
      subtitle: 'Functional Fitness\nHeavy Lifter\nTrail Runner\nClimb Every Mountain',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.red.shade600, Colors.orange.shade600],
      ),
      icon: Icons.fitness_center,
      image: 'assets/images/peak_condition.jpg',
    ),
    AIMatchCategory(
      title: 'Taste Makers',
      subtitle: 'Natural Wine Connoisseur\nCraft Cocktail Explorer\nStreet Food Scout\nSpecialty Coffee Snob',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.amber.shade700, Colors.deepOrange.shade600],
      ),
      icon: Icons.local_bar,
      image: 'assets/images/taste_makers.jpg',
    ),
    AIMatchCategory(
      title: 'Next Level',
      subtitle: 'Console Gamer\nPC Master Race\nEsports Fanatic\nRetro Gaming',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.blueGrey.shade900, Colors.grey.shade700],
      ),
      icon: Icons.sports_esports,
      image: 'assets/images/next_level.jpg',
    ),
    AIMatchCategory(
      title: 'The Algorithm',
      subtitle: 'Content Creator\nMeme Lord\nStream Squad\nDigital Nomad',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.cyan.shade700, Colors.blue.shade700],
      ),
      icon: Icons.trending_up,
      image: 'assets/images/algorithm.jpg',
    ),
    AIMatchCategory(
      title: 'On Repeat',
      subtitle: 'Vinyl Vibes\nK-Wave (K-Pop)\nHip-Hop Head\nFestival Flow',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.purple.shade700, Colors.deepPurple.shade700],
      ),
      icon: Icons.music_note,
      image: 'assets/images/on_repeat.jpg',
    ),
    AIMatchCategory(
      title: 'The Fandom',
      subtitle: 'Wizarding World\nAnime Universe\nSuperhero Saga\nComic-Con Veteran',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.red.shade400, Colors.orange.shade400],
      ),
      icon: Icons.auto_awesome_motion,
      image: 'assets/images/fandom.jpg',
    ),
    AIMatchCategory(
      title: 'Change Makers',
      subtitle: 'Climate Advocate\nHuman Rights\nActivist at Heart\nCommunity Builder',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.green.shade700, Colors.teal.shade700],
      ),
      icon: Icons.volunteer_activism,
      image: 'assets/images/change_makers.jpg',
    ),
    AIMatchCategory(
      title: 'Good Chaos',
      subtitle: 'Chaotic Good\nThrill Seeker\nFestival Goer',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.yellow.shade700, Colors.orange.shade700],
      ),
      icon: Icons.celebration,
      image: 'assets/images/good_chaos.jpg',
    ),
    AIMatchCategory(
      title: 'Hearth & Home',
      subtitle: 'Couch Connoisseur\nHome Chef\nBoard Game Night\nSeries Binger',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.orange.shade400, Colors.red.shade400],
      ),
      icon: Icons.home,
      image: 'assets/images/hearth_home.jpg',
    ),
    AIMatchCategory(
      title: 'The Reset',
      subtitle: 'Digital Detox Enthusiast\nCold Plunge Advocate\nRest Day Devotee',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.blue.shade300, Colors.teal.shade300],
      ),
      icon: Icons.refresh,
      image: 'assets/images/reset.jpg',
    ),
    AIMatchCategory(
      title: 'Flavor Finders',
      subtitle: 'Boba Devotee\nPlant-Based Power\nBrunch Aficionado\nMocktail Mixologist',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.pink.shade300, Colors.purple.shade300],
      ),
      icon: Icons.restaurant,
      image: 'assets/images/flavor_finders.jpg',
    ),
    AIMatchCategory(
      title: 'Player Two Found',
      subtitle: 'Tabletop Adventurer\nMobile Gamer\nCooperative Games',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.green.shade400, Colors.blue.shade400],
      ),
      icon: Icons.people,
      image: 'assets/images/player_two.jpg',
    ),
    AIMatchCategory(
      title: 'The Vibe Council',
      subtitle: 'Soft Life Advocate\nIntentional Living\nPlaylist Curator',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.purple.shade300, Colors.blue.shade300],
      ),
      icon: Icons.psychology,
      image: 'assets/images/vibe_council.jpg',
    ),
    AIMatchCategory(
      title: 'Uncharted',
      subtitle: 'Water Baby (Surfing Paddleboarding)\nSlope Side (Skiing Snowboarding)\nBeach Bum',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.blue.shade500, Colors.cyan.shade500],
      ),
      icon: Icons.landscape,
      image: 'assets/images/uncharted.jpg',
    ),
    AIMatchCategory(
      title: 'City Pulse',
      subtitle: 'Cafe Crawling\nExhibit Explorer\nPub Quiz Pro\nThrift Treasure Hunter',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.grey.shade800, Colors.brown.shade700],
      ),
      icon: Icons.location_city,
      image: 'assets/images/city_pulse.jpg',
    ),
    AIMatchCategory(
      title: 'Gainful Pursuits',
      subtitle: 'Yoga Flow\nPole Artistry\nCycle Path\nGym Rat',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.red.shade500, Colors.pink.shade500],
      ),
      icon: Icons.sports_gymnastics,
      image: 'assets/images/gainful_pursuits.jpg',
    ),
    AIMatchCategory(
      title: 'Creative Current',
      subtitle: 'Creative Coding\nDesigning My Space\nMidnight Chef\nMusical Writing',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.indigo.shade500, Colors.purple.shade500],
      ),
      icon: Icons.brush,
      image: 'assets/images/creative_current.jpg',
    ),
    AIMatchCategory(
      title: 'Hyperfixation Station',
      subtitle: 'Manga & More\nCriterion Collection\nTrue Crime Junkie\nAnime Archivist',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.deepPurple.shade500, Colors.pink.shade500],
      ),
      icon: Icons.video_library,
      image: 'assets/images/hyperfixation.jpg',
    ),
    AIMatchCategory(
      title: 'The Conscious Collective',
      subtitle: 'Equality for All\nMental Health Ally\nSustainable Living',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.teal.shade600, Colors.green.shade600],
      ),
      icon: Icons.eco,
      image: 'assets/images/conscious_collective.jpg',
    ),
    AIMatchCategory(
      title: 'Band Camp',
      subtitle: 'J-Beats (J-Pop)\nIndie Sounds\nMetalhead\nHouse & Techno',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.black87, Colors.grey.shade900],
      ),
      icon: Icons.headphones,
      image: 'assets/images/band_camp.jpg',
    ),
    AIMatchCategory(
      title: 'The Guild',
      subtitle: 'Fantasy Realms\nDungeons & Dragons\nCosplay',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.brown.shade800, Colors.orange.shade800],
      ),
      icon: Icons.castle,
      image: 'assets/images/guild.jpg',
    ),
    AIMatchCategory(
      title: 'Slow Living',
      subtitle: 'Green Thumb\nMaster Baker\nIntentional Rest\nReading',
      backgroundColor: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.green.shade300, Colors.brown.shade300],
      ),
      icon: Icons.spa,
      image: 'assets/images/slow_living.jpg',
    ),
  ];

  final ScrollController _scrollController = ScrollController();
  bool _showHeader = true;
  double _lastScrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    final currentOffset = _scrollController.offset;

    if (currentOffset <= 0) {
      if (!_showHeader) {
        setState(() => _showHeader = true);
      }
    } else if (currentOffset > _lastScrollOffset && currentOffset > 50) {
      if (_showHeader) {
        setState(() => _showHeader = false);
      }
    } else if (currentOffset < _lastScrollOffset && currentOffset < 100) {
      if (!_showHeader) {
        setState(() => _showHeader = true);
      }
    }

    _lastScrollOffset = currentOffset;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'AI Matching',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _showHeader ? 120 : 0,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: _showHeader ? 1 : 0,
              child: _buildFancyWelcomeHeader(),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                controller: _scrollController,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.8,
                ),
                itemCount: _aiCategories.length,
                itemBuilder: (context, index) {
                  return _AIMatchCategoryCard(category: _aiCategories[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFancyWelcomeHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple.shade50,
            Colors.pink.shade50,
            Colors.blue.shade50,
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purple.shade400, Colors.pink.shade400],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Find Your Tribe',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        foreground: Paint()
                          ..shader = LinearGradient(
                            colors: [
                              Colors.purple.shade700,
                              Colors.pink.shade600,
                            ],
                          ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Discover people who share your unique passions and interests',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AIMatchCategory {
  final String title;
  final String subtitle;
  final Gradient backgroundColor;
  final IconData icon;
  final String image;

  AIMatchCategory({
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.icon,
    required this.image,
  });
}

class _AIMatchCategoryCard extends StatelessWidget {
  final AIMatchCategory category;

  const _AIMatchCategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _openCategoryUsers(context, category);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: category.backgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.1),
                    Colors.black.withOpacity(0.3),
                  ],
                ),
              ),
            ),

            Positioned(
              top: 16,
              left: 16,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  category.icon,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    category.title,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category.subtitle,
                    style: GoogleFonts.inter(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                      height: 1.3,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            Positioned(
              top: 12,
              right: 12,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: Colors.grey[800],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCategoryUsers(BuildContext context, AIMatchCategory category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryUsersPage(category: category),
      ),
    );
  }
}

class CategoryUsersPage extends ConsumerStatefulWidget {
  final AIMatchCategory category;

  const CategoryUsersPage({super.key, required this.category});

  @override
  ConsumerState<CategoryUsersPage> createState() => _CategoryUsersPageState();
}

class _CategoryUsersPageState extends ConsumerState<CategoryUsersPage> {
  final List<CategoryUser> _categoryUsers = [
    CategoryUser(
      id: '1',
      name: 'Irem',
      age: 24,
      compatibility: 92,
      sharedInterests: ['Main Character Energy', 'Aura Reader'],
      isVerified: true,
      image: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400',
    ),
    CategoryUser(
      id: '2',
      name: 'Sarah',
      age: 26,
      compatibility: 88,
      sharedInterests: ['Manifesting My Best Life'],
      isVerified: false,
      image: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
    ),
    CategoryUser(
      id: '3',
      name: 'Blyssa',
      age: 23,
      compatibility: 95,
      sharedInterests: ['Aura Reader', 'Manifesting My Best Life'],
      isVerified: true,
      image: 'https://images.unsplash.com/photo-1544725176-7c40e5a71c5e?w=400',
    ),
    CategoryUser(
      id: '4',
      name: 'Valen',
      age: 28,
      compatibility: 85,
      sharedInterests: ['Main Character Energy'],
      isVerified: false,
      image: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
    ),
    CategoryUser(
      id: '5',
      name: 'Danavsha',
      age: 25,
      compatibility: 91,
      sharedInterests: ['Aura Reader', 'Manifesting'],
      isVerified: true,
      image: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400',
    ),
    CategoryUser(
      id: '6',
      name: 'Gloria',
      age: 27,
      compatibility: 87,
      sharedInterests: ['Main Character Energy'],
      isVerified: false,
      image: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
    ),
    CategoryUser(
      id: '7',
      name: 'Anuja',
      age: 24,
      compatibility: 89,
      sharedInterests: ['Aura Reader'],
      isVerified: true,
      image: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=400',
    ),
    CategoryUser(
      id: '8',
      name: 'Ambe',
      age: 29,
      compatibility: 84,
      sharedInterests: ['Manifesting My Best Life'],
      isVerified: false,
      image: 'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?w=400',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              widget.category.backgroundColor.colors.first,
              widget.category.backgroundColor.colors.last,
              Colors.black.withOpacity(0.9),
            ],
            stops: const [0.0, 0.3, 1.0],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            // Compact Header with Interests
            SliverAppBar(
              expandedHeight: 140,
              floating: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: _buildHeaderWithInterests(),
              ),
              backgroundColor: Colors.transparent,
              leading: _buildBackButton(),
            ),

            // Users Grid
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.7,
                ),
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    return _CompactUserCard(
                      user: _categoryUsers[index],
                      onChat: () => _connectUser(context, ref, _categoryUsers[index]),
                      onRemove: () => _removeUser(_categoryUsers[index]),
                    );
                  },
                  childCount: _categoryUsers.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderWithInterests() {
    return Container(
      decoration: BoxDecoration(
        gradient: widget.category.backgroundColor,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    widget.category.icon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.category.title,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.category.subtitle.replaceAll('\n', ' • '),
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 16),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  void _connectUser(BuildContext context, WidgetRef ref, CategoryUser user) {
    final userProfile = UserProfile(
      id: user.id,
      name: user.name,
      age: user.age,
      bio: 'Loves ${user.sharedInterests.join(', ')}',
      photos: [user.image],
      interests: user.sharedInterests,
      distance: 0.0,
      isOnline: true,
      lastSeen: DateTime.now(),
      isVerified: user.isVerified,
      location: 'Unknown',
      tags: user.sharedInterests,
      profession: 'Professional',
      company: '',
      education: '',
      isFavourite: false,
      isBlocked: false,
    );

    final connectedUsersNotifier = ref.read(connectedUsersProvider.notifier);
    connectedUsersNotifier.addUser(userProfile);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChatScreen(user: userProfile),
      ),
    );
  }

  void _removeUser(CategoryUser user) {
    setState(() {
      _categoryUsers.remove(user);
    });
  }
}

class _CompactUserCard extends StatelessWidget {
  final CategoryUser user;
  final VoidCallback onChat;
  final VoidCallback onRemove;

  const _CompactUserCard({
    required this.user,
    required this.onChat,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // User Image
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: NetworkImage(user.image),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Gradient overlay for better text visibility
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.8),
                  Colors.transparent,
                  Colors.transparent,
                  Colors.black.withOpacity(0.3),
                ],
              ),
            ),
          ),

          // User info at bottom
          Positioned(
            bottom: 8,
            left: 8,
            right: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      user.name,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${user.age}',
                      style: GoogleFonts.inter(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (user.isVerified)
                      const Icon(
                        Icons.verified_rounded,
                        color: Colors.blue,
                        size: 12,
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Compatibility badge
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_rounded,
                    color: _getCompatibilityColor(user.compatibility),
                    size: 12,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${user.compatibility}%',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Action buttons - Vertical center right
          Positioned(
            right: 8,
            top: 0,
            bottom: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Remove button with glow effect
                _ActionButton(
                  icon: Icons.close_rounded,
                  onTap: onRemove,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                // Chat button with glow effect
                _ActionButton(
                  icon: Icons.chat_rounded,
                  onTap: onChat,
                  color: Colors.green,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getCompatibilityColor(int compatibility) {
    if (compatibility >= 90) return Colors.green;
    if (compatibility >= 80) return const Color(0xFF7B61FF);
    if (compatibility >= 70) return Colors.orange;
    return Colors.red;
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _ActionButton({
    required this.icon,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 18,
        ),
      ),
    );
  }
}

class CategoryUser {
  final String id;
  final String name;
  final int age;
  final int compatibility;
  final List<String> sharedInterests;
  final bool isVerified;
  final String image;

  CategoryUser({
    required this.id,
    required this.name,
    required this.age,
    required this.compatibility,
    required this.sharedInterests,
    required this.isVerified,
    required this.image,
  });
}