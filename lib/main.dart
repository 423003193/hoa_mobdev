import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'widgets/glassmorphic_card.dart';

void main() => runApp(const LocationApp());

class LocationApp extends StatelessWidget {
  const LocationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LocationHomePage(),
    );
  }
}

class LocationHomePage extends StatefulWidget {
  const LocationHomePage({super.key});

  @override
  State<LocationHomePage> createState() => _LocationHomePageState();
}

class _LocationHomePageState extends State<LocationHomePage> {
  Position? _position;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _error = 'Location services are disabled.');
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _error = 'Location permissions are denied.');
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() => _error = 'Location permissions are permanently denied.');
        return;
      }
      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _position = position;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'GeoGlass',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 26,
            letterSpacing: 1.2,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Colors.black38,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Icon(Icons.explore, color: Colors.white, size: 32),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF00B4D8),
                  Color(0xFF48CAE4),
                  Color(0xFF90E0EF),
                  Color(0xFFCAF0F8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Decorative bubbles
          Positioned(
            top: 80,
            left: 30,
            child: _bubble(60, Colors.white.withOpacity(0.13)),
          ),
          Positioned(
            bottom: 120,
            right: 40,
            child: _bubble(40, Colors.white.withOpacity(0.10)),
          ),
          Positioned(
            top: 200,
            right: 80,
            child: _bubble(28, Colors.white.withOpacity(0.09)),
          ),
          // Main glassmorphic card
          Center(
            child: GlassmorphicCard(
              width: 340,
              height: 400,
              borderRadius: 32,
              blur: 18,
              opacity: 0.18,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.location_on, color: Color(0xFF00B4D8), size: 32),
                        SizedBox(width: 8),
                        Text(
                          'Your Location',
                          style: TextStyle(
                            color: Color(0xFF0B2234),
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    // Animated location icon
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueAccent.withOpacity(0.18),
                            blurRadius: 24,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: const Color(0xFF00B4D8),
                        child: Icon(Icons.my_location, size: 54, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else if (_position == null)
                      const CircularProgressIndicator(color: Color(0xFF00B4D8))
                    else ...[
                      _infoRow('Latitude', _position!.latitude.toStringAsFixed(5)),
                      const SizedBox(height: 10),
                      _infoRow('Longitude', _position!.longitude.toStringAsFixed(5)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF00B4D8),
        icon: const Icon(Icons.refresh, color: Colors.white),
        label: const Text('Refresh', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: _fetchLocation,
        tooltip: 'Refresh Location',
        elevation: 6,
      ),
    );
  }

  // Helper for decorative bubbles
  Widget _bubble(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }

  // Helper for info rows
  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            color: Color(0xFF0B2234),
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF00B4D8),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ],
    );
  }
}
