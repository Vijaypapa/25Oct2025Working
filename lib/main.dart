import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/providers.dart';
import 'features/nearby/nearby_page.dart';
import 'features/match/match_page.dart';
import 'features/messages/messages_page.dart';
import 'features/friends/friends_page.dart';
import 'features/profile/profile_page.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Chattrix',
      themeMode: themeMode,
      theme: ThemeData.light().copyWith(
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
      ),
      darkTheme: ThemeData.dark().copyWith(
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
      ),
      home: const MainApp(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key});

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const NearbyPage(),
    const MatchPage(),
    const MessagesPage(),
    const FriendsPage(),
    const ProfilePage(),
  ];

  // Romantic gradient colors for each tab
  final List<List<Color>> _activeGradients = [
    [const Color(0xFFFF6B9D), const Color(0xFFFF8E53)], // Pink to Orange
    [const Color(0xFFFF6B9D), const Color(0xFFE84393)], // Pink to Deep Pink
    [const Color(0xFF00D4FF), const Color(0xFF0099FF)], // Cyan to Blue
    [const Color(0xFF9C88FF), const Color(0xFF7B61FF)], // Purple to Deep Purple
    [const Color(0xFFFFD166), const Color(0xFFFFB347)], // Yellow to Orange
  ];

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(isDarkModeProvider);

    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        height: 85,
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.5)
                  : Colors.black.withOpacity(0.15),
              blurRadius: 25,
              spreadRadius: 3,
              offset: const Offset(0, -5),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(5, (index) {
            final isActive = _currentIndex == index;
            return GestureDetector(
              onTap: () => setState(() => _currentIndex = index),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated Container for icon background
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: isActive ? 55 : 45,
                    height: isActive ? 55 : 45,
                    decoration: BoxDecoration(
                      gradient: isActive
                          ? LinearGradient(
                        colors: _activeGradients[index],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                          : null,
                      color: isActive ? null : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isActive
                            ? Colors.transparent
                            : isDarkMode
                            ? Colors.grey.shade700
                            : Colors.grey.shade300,
                        width: 2,
                      ),
                      boxShadow: isActive
                          ? [
                        BoxShadow(
                          color: _activeGradients[index][0].withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 5,
                          offset: const Offset(0, 5),
                        ),
                      ]
                          : [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDarkMode ? 0.1 : 0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: _buildTrendyIcon(index, isActive, isDarkMode),
                        ),

                        // Notification badges
                        if ((index == 2 || index == 3) && isActive)
                          Positioned(
                            top: 5,
                            right: 5,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.red,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  index == 2 ? '5' : '3',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Active indicator with label
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: isActive ? 6 : 0,
                    height: isActive ? 6 : 0,
                    decoration: BoxDecoration(
                      color: _activeGradients[index][0],
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (isActive) ...[
                    const SizedBox(height: 2),
                    Text(
                      _getLabel(index),
                      style: TextStyle(
                        color: isDarkMode ? Colors.white : _activeGradients[index][0],
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildTrendyIcon(int index, bool isActive, bool isDarkMode) {
    final iconSize = isActive ? 28.0 : 22.0;
    final iconColor = isActive ? Colors.white : (isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600);

    switch (index) {
      case 0: // Nearby - Location icon
        return Icon(Icons.location_on_rounded, size: iconSize, color: iconColor);
      case 1: // Match - Heart icon
        return Icon(Icons.favorite_rounded, size: iconSize, color: iconColor);
      case 2: // Messages - Chat icon
        return Icon(Icons.forum_rounded, size: iconSize, color: iconColor);
      case 3: // Friends - People icon
        return Icon(Icons.diversity_3_rounded, size: iconSize, color: iconColor);
      case 4: // Profile - Person icon
        return Icon(Icons.account_circle_rounded, size: iconSize, color: iconColor);
      default:
        return const Icon(Icons.circle);
    }
  }

  String _getLabel(int index) {
    switch (index) {
      case 0: return 'Nearby';
      case 1: return 'Match';
      case 2: return 'Chat';
      case 3: return 'Friends';
      case 4: return 'Profile';
      default: return '';
    }
  }
}