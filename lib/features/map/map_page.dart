import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class MapPage extends StatefulWidget {
  final LatLng? initialLocation;

  const MapPage({super.key, this.initialLocation});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Map View'),
      ),
      body: Center(
        child: Text('Map will be implemented here'),
      ),
    );
  }
}