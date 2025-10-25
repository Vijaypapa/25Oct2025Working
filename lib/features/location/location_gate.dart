import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:chattrix/core/services/location_service.dart';
import 'package:chattrix/main_app.dart';

class LocationGate extends ConsumerStatefulWidget {
  const LocationGate({super.key});

  @override
  ConsumerState<LocationGate> createState() => _LocationGateState();
}

class _LocationGateState extends ConsumerState<LocationGate> {
  bool _isChecking = true;
  bool _hasLocation = false;

  @override
  void initState() {
    super.initState();
    _checkLocation();
  }

  Future<void> _checkLocation() async {
    final isEnabled = await LocationService.isLocationEnabled();
    final position = await LocationService.getCurrentLocation();

    setState(() {
      _hasLocation = isEnabled && position != null;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!_hasLocation) {
      return LocationPermissionScreen(onRetry: _checkLocation);
    }

    return const MainApp(); // Remove const if still issues, but this should work now
  }
}

class LocationPermissionScreen extends StatelessWidget {
  final VoidCallback onRetry;

  const LocationPermissionScreen({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 100,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 32),
            Text(
              'Location Required',
              style: Theme.of(context).textTheme.displayLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Chattrix needs your location to show people near you. Please enable location services to continue.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () async {
                await LocationService.openLocationSettings();
                onRetry();
              },
              child: const Text('Open Settings'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}