import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'location_service.dart';

class AppStartupService {
  static Future<LocationStatus> initializeApp() async {
    // Check location status on app startup
    return await LocationService.checkLocationStatus();
  }
}

// Provider for app startup state
final appStartupProvider = FutureProvider<LocationStatus>((ref) async {
  return await AppStartupService.initializeApp();
});

// Provider to track if location dialog has been shown
final locationDialogShownProvider = StateProvider<bool>((ref) => false);