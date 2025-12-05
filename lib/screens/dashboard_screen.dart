// lib/screens/dashboard_screen.dart
import 'package:dashboard/viewmodels/auth_viewmodel.dart';
import 'package:dashboard/viewmodels/location_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as google_maps;
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  google_maps.GoogleMapController? _mapController;

  // AnimationController: duration will be set when Lottie is loaded
  late final AnimationController _avatarController = AnimationController(
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    // ❌ DO NOT call _avatarController.repeat() here.
    // We will start the animation only after Lottie has loaded
    // and provided the proper composition.duration.
  }

  @override
  void dispose() {
    _avatarController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _logout() {
    Provider.of<AuthViewModel>(context, listen: false).logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context);
    final locationVM = Provider.of<LocationViewModel>(context);
    final user = authVM.user;
    final position = locationVM.position;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
            tooltip: "Logout",
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // Glowing Animated Avatar
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.shade400,
                      Colors.deepPurple.shade800,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.6),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 75,
                  backgroundColor: Colors.white,
                  child: ClipOval(
                    child: Lottie.asset(
                      'assets/lottie/user_avatar.json',
                      controller: _avatarController,
                      fit: BoxFit.cover,
                      onLoaded: (composition) {
                        if (!mounted) return;
                        _avatarController
                          ..duration = composition.duration
                          ..repeat(); // ✅ safe: duration is now set
                      },
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // User Info Card
            if (user != null)
              Card(
                elevation: 12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                shadowColor: Colors.deepPurple.withOpacity(0.3),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 32,
                    horizontal: 28,
                  ),
                  child: Column(
                    children: [
                      _infoRow(Icons.person_outline_rounded, "Name", user.name),
                      const Divider(height: 36, indent: 20, endIndent: 20),
                      _infoRow(Icons.email_outlined, "Email", user.email),
                      const Divider(height: 36, indent: 20, endIndent: 20),
                      _infoRow(
                        Icons.phone_android_rounded,
                        "Phone",
                        user.phone,
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 50),

            // Location Title
            Text(
              "Your Current Location",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 20),

            // Map + Loading Animation
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Container(
                height: 430,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: position == null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Lottie.asset(
                            'assets/lottie/location.json',
                            repeat: true,
                            fit: BoxFit.cover,
                          ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 5,
                                ),
                                SizedBox(height: 24),
                                Text(
                                  "Fetching your location...",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        blurRadius: 15,
                                        color: Colors.black54,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : google_maps.GoogleMap(
                        initialCameraPosition: google_maps.CameraPosition(
                          target: google_maps.LatLng(
                            position.latitude,
                            position.longitude,
                          ),
                          zoom: 16.5,
                        ),
                        markers: {
                          google_maps.Marker(
                            markerId: const google_maps.MarkerId(
                              'current_location',
                            ),
                            position: google_maps.LatLng(
                              position.latitude,
                              position.longitude,
                            ),
                            infoWindow: const google_maps.InfoWindow(
                              title: "You are here",
                              snippet: "Current Location",
                            ),
                            icon:
                                google_maps
                                    .BitmapDescriptor.defaultMarkerWithHue(
                                  google_maps.BitmapDescriptor.hueViolet,
                                ),
                          ),
                        },
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                        zoomControlsEnabled: true,
                        mapToolbarEnabled: false,
                        onMapCreated: (controller) =>
                            _mapController = controller,
                      ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.deepPurple, size: 32),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey[600], fontSize: 15),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
