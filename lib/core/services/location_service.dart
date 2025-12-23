import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math' as math; // Add this import

enum LocationStatus {
  enabled,
  disabled,
  denied,
  deniedForever,
}

class LocationService {
  static Future<LocationStatus> checkLocationStatus() async {
    try {
      // Check if location service is enabled
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        return LocationStatus.disabled;
      }

      // Check location permission
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        return LocationStatus.denied;
      }

      if (permission == LocationPermission.deniedForever) {
        return LocationStatus.deniedForever;
      }

      return LocationStatus.enabled;
    } catch (e) {
      print('Error checking location status: $e');
      // If there's any error, return denied to proceed with app
      return LocationStatus.denied;
    }
  }

  // Add the missing method
  static Future<bool> checkLocationPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (e) {
      print('Error checking location permission: $e');
      return false;
    }
  }

  static Future<bool> requestLocationPermission() async {
    try {
      final status = await Geolocator.requestPermission();
      return status == LocationPermission.whileInUse ||
          status == LocationPermission.always;
    } catch (e) {
      print('Error requesting location permission: $e');
      return false;
    }
  }

  static Future<bool> turnOnLocationDirectly() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (e) {
      print('Error turning on location: $e');
      return false;
    }
  }

  static Future<void> openLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (e) {
      print('Error opening location settings: $e');
    }
  }

  static Future<Position?> getCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );
    } catch (e) {
      print('Error getting current position: $e');
      return null;
    }
  }

  // Add these new methods for location functionality
  static Future<LatLng?> getCurrentLatLng() async {
    try {
      final position = await getCurrentPosition();
      if (position != null) {
        return LatLng(position.latitude, position.longitude);
      }
      return null;
    } catch (e) {
      print('Error getting current latlng: $e');
      return null;
    }
  }

  static Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 10, // meters
      ),
    );
  }

  static double calculateDistance(LatLng start, LatLng end) {
    final double lat1 = start.latitude * (math.pi / 180.0);
    final double lon1 = start.longitude * (math.pi / 180.0);
    final double lat2 = end.latitude * (math.pi / 180.0);
    final double lon2 = end.longitude * (math.pi / 180.0);

    const double earthRadius = 6371.0; // kilometers

    final double dLat = lat2 - lat1;
    final double dLon = lon2 - lon1;

    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) * math.cos(lat2) * math.sin(dLon / 2) * math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }
}