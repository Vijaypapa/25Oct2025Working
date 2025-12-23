import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class OpenStreetMap extends StatefulWidget {
  final LatLng? initialCenter;
  final double initialZoom;
  final List<Marker>? markers;
  final bool showCurrentLocation;
  final bool interactive;
  final Function(LatLng)? onTap;

  const OpenStreetMap({
    Key? key,
    this.initialCenter,
    this.initialZoom = 13.0,
    this.markers,
    this.showCurrentLocation = false,
    this.interactive = true,
    this.onTap,
  }) : super(key: key);

  @override
  State<OpenStreetMap> createState() => _OpenStreetMapState();
}

class _OpenStreetMapState extends State<OpenStreetMap> {
  final MapController _mapController = MapController();
  LatLng? _currentCenter;

  @override
  void initState() {
    super.initState();
    _currentCenter = widget.initialCenter;
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        center: _currentCenter ?? const LatLng(40.7128, -74.0060), // Default to NYC
        zoom: widget.initialZoom,
        interactiveFlags: widget.interactive
            ? InteractiveFlag.all
            : InteractiveFlag.none,
        onTap: (tapPosition, point) {
          widget.onTap?.call(point);
        },
      ),
      children: [
        // OpenStreetMap Tile Layer
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.chattrix',
        ),
        // Marker Layer
        if (widget.markers != null && widget.markers!.isNotEmpty)
          MarkerLayer(markers: widget.markers!),
        // Current Location Marker (if enabled)
        if (widget.showCurrentLocation && _currentCenter != null)
          MarkerLayer(
            markers: [
              Marker(
                point: _currentCenter!,
                width: 40,
                height: 40,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blue, width: 2),
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.blue,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  void moveToLocation(LatLng location, {double zoom = 13.0}) {
    _mapController.move(location, zoom);
    setState(() {
      _currentCenter = location;
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}
