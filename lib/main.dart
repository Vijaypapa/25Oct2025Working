import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/providers.dart';
import 'features/nearby/nearby_page.dart';
import 'features/match/match_page.dart';
import 'features/messages/messages_page.dart';
import 'features/friends/friends_page.dart';
import 'features/profile/profile_page.dart';
import 'features/social_feed/social_feed_page.dart';
import 'features/social_feed/utils/mock_data.dart';
import 'core/services/location_service.dart';
import 'core/widgets/location_enable_dialog.dart';
import 'package:latlong2/latlong.dart';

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
      home: const AppStartupHandler(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AppStartupHandler extends ConsumerStatefulWidget {
  const AppStartupHandler({super.key});

  @override
  ConsumerState<AppStartupHandler> createState() => _AppStartupHandlerState();
}

class _AppStartupHandlerState extends ConsumerState<AppStartupHandler> {
  bool _locationDialogShown = false;
  bool _isCheckingLocation = true;
  bool _initializationComplete = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _initializeLocation();
    _proceedToMainApp();
  }

  Future<void> _initializeLocation() async {
    try {
      // Check location status
      final locationStatus = await LocationService.checkLocationStatus();
      print('Location status: $locationStatus');

      if (locationStatus == LocationStatus.enabled) {
        // Get current position and store it in provider
        final position = await LocationService.getCurrentPosition();
        if (position != null) {
          final currentLocation = LatLng(position.latitude, position.longitude);
          ref.read(currentLocationProvider.notifier).state = currentLocation;
          print('Current location set: $currentLocation');

          // Also update nearby users based on current location
          _updateNearbyUsers(currentLocation);
        }
      } else if (!_locationDialogShown) {
        // Show location dialog if not enabled
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showLocationDialog();
          });
        }
        return; // Wait for user action
      }
    } catch (e) {
      print('Error initializing location: $e');
    }
  }

  void _updateNearbyUsers(LatLng currentLocation) {
    // This is where you would fetch real nearby users from your backend
    // For now, we'll just update the provider with mock data
    final nearbyUsers = [
      LatLng(currentLocation.latitude + 0.01, currentLocation.longitude + 0.01),
      LatLng(currentLocation.latitude - 0.01, currentLocation.longitude - 0.01),
      LatLng(currentLocation.latitude + 0.02, currentLocation.longitude),
    ];
    ref.read(nearbyUsersProvider.notifier).state = nearbyUsers;
  }

  void _proceedToMainApp() {
    if (mounted) {
      setState(() {
        _isCheckingLocation = false;
        _initializationComplete = true;
      });
    }
  }

  void _showLocationDialog() {
    _locationDialogShown = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => LocationEnableDialog(
        isFirstTime: true,
        onTurnOn: _handleTurnOn,
        onCancel: () {
          _proceedToMainApp();
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _handleTurnOn() async {
    Navigator.pop(context); // Close dialog

    try {
      bool success = false;

      // First request permission
      success = await LocationService.requestLocationPermission();

      // If permission granted, try to enable location services and get location
      if (success) {
        success = await LocationService.turnOnLocationDirectly();

        if (success) {
          // Get current position after enabling
          final position = await LocationService.getCurrentPosition();
          if (position != null) {
            final currentLocation = LatLng(position.latitude, position.longitude);
            ref.read(currentLocationProvider.notifier).state = currentLocation;
            _updateNearbyUsers(currentLocation);
            _showSuccessMessage();
          }
        }
      }

      if (!success) {
        _showErrorMessage();
      }
    } catch (e) {
      print('Error handling location turn on: $e');
      _showErrorMessage();
    } finally {
      _proceedToMainApp();
    }
  }

  void _showSuccessMessage() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Location enabled successfully!"),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showErrorMessage() {
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) => AlertDialog(
          title: const Text("Location Required"),
          content: const Text("Please enable location services to use all features of Chattrix."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Continue Anyway"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                LocationService.openLocationSettings();
              },
              child: const Text("Open Settings"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_initializationComplete) {
      return const MainApp();
    }

    return _buildSplashScreen();
  }

  Widget _buildSplashScreen() {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bolt, size: 80, color: Color(0xFF7B61FF)),
            const SizedBox(height: 20),
            const Text(
              'CHATTRIX',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF7B61FF),
              ),
            ),
            const SizedBox(height: 20),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(const Color(0xFF7B61FF)),
            ),
            const SizedBox(height: 10),
            Text(
              _isCheckingLocation ? 'Setting up location...' : 'Setting up your experience...',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            if (_isCheckingLocation) ...[
              const SizedBox(height: 20),
              TextButton(
                onPressed: _proceedToMainApp,
                child: const Text(
                  'Skip Location Setup',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(currentTabIndexProvider);
    final isDarkMode = ref.watch(isDarkModeProvider);

    final List<Widget> _pages = [
      const NearbyPage(),
      const MatchPage(),
      const SocialFeedPage(),
      const MessagesPage(),
      const FriendsPage(),
    ];

    final List<List<Color>> _activeGradients = [
      [const Color(0xFFFF6B9D), const Color(0xFFFF8E53)],
      [const Color(0xFFFF6B9D), const Color(0xFFE84393)],
      [const Color(0xFFFF6B6B), const Color(0xFFFFD166)],
      [const Color(0xFF00D4FF), const Color(0xFF0099FF)],
      [const Color(0xFF9C88FF), const Color(0xFF7B61FF)],
    ];

    return Scaffold(
      body: _pages[currentIndex],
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
            final isActive = currentIndex == index;
            return GestureDetector(
              onTap: () => ref.read(currentTabIndexProvider.notifier).state = index,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
                        if ((index == 3 || index == 4) && isActive)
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
                                  index == 3 ? '5' : '3',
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
      case 0: return Icon(Icons.location_on_rounded, size: iconSize, color: iconColor);
      case 1: return Icon(Icons.favorite_rounded, size: iconSize, color: iconColor);
      case 2: return Icon(Icons.rocket_launch_rounded, size: iconSize, color: iconColor);
      case 3: return Icon(Icons.forum_rounded, size: iconSize, color: iconColor);
      case 4: return Icon(Icons.diversity_3_rounded, size: iconSize, color: iconColor);
      default: return const Icon(Icons.circle);
    }
  }

  String _getLabel(int index) {
    switch (index) {
      case 0: return 'Nearby';
      case 1: return 'Match';
      case 2: return 'Social';
      case 3: return 'Chat';
      case 4: return 'Friends';
      default: return '';
    }
  }
}
