// lib/screens/home_screen.dart
import 'package:dashboard/viewmodels/location_viewmodel.dart';
import 'package:dashboard/viewmodels/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _isRequesting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Auto-check location when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLocationStatus();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkLocationStatus();
    }
  }

  Future<void> _checkLocationStatus() async {
    if (!mounted || _isRequesting) return;

    final locationVM = Provider.of<LocationViewModel>(context, listen: false);

    // If location is disabled OR we don't yet have a position,
    // trigger the request flow.
    if (!locationVM.isLocationEnabled || locationVM.position == null) {
      await _requestLocationAccess();
      return;
    }

    // If location is enabled but position is still null (rare edge),
    // try fetching once.
    if (locationVM.position == null) {
      setState(() => _isRequesting = true);
      await locationVM.getCurrentLocation();
      if (mounted) setState(() => _isRequesting = false);
    }
  }

  Future<void> _requestLocationAccess() async {
    if (!mounted || _isRequesting) return;
    final locationVM = Provider.of<LocationViewModel>(context, listen: false);

    // First: Check if location service is enabled
    if (!locationVM.isLocationEnabled) {
      bool? result = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.location_off, color: Colors.red, size: 32),
              SizedBox(width: 12),
              Text("Location Disabled"),
            ],
          ),
          content: const Text(
            "Please enable location services in your phone settings to use this app.",
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.settings),
              label: const Text("Open Settings"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
              ),
            ),
          ],
        ),
      );

      if (result == true) {
        await Geolocator.openLocationSettings();
        // Give system time to apply changes
        await Future.delayed(const Duration(seconds: 2));

        if (!mounted) return;

        // After user returns from settings, actively try to get location
        setState(() => _isRequesting = true);
        await locationVM.getCurrentLocation();
        if (mounted) setState(() => _isRequesting = false);
      }
      return;
    }

    // Location service is ON → request permission + get location via ViewModel
    setState(() => _isRequesting = true);
    await locationVM.getCurrentLocation();
    if (mounted) setState(() => _isRequesting = false);
  }

  @override
  Widget build(BuildContext context) {
    final locationVM = Provider.of<LocationViewModel>(context);
    final themeVM = Provider.of<ThemeViewModel>(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Location Status UI
            if (!locationVM.isLocationEnabled) ...[
              // Location Service OFF
              Lottie.asset(
                'assets/lottie/location_off.json', // Optional: add this for extra beauty
                height: 180,
                repeat: true,
              ),
              const SizedBox(height: 20),
              const Text(
                'Location is Turned Off',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'We need your location to show you on the map',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ] else if (locationVM.position == null) ...[
              // Location ON but no position yet (permission denied or loading)
              Lottie.asset(
                'assets/lottie/location_searching.json', // Optional beautiful animation
                height: 180,
                repeat: true,
              ),
              const SizedBox(height: 20),
              Text(
                _isRequesting
                    ? "Requesting location..."
                    : "Location Permission Required",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (!_isRequesting)
                const Text(
                  'Tap Retry to grant permission',
                  style: TextStyle(color: Colors.orange),
                ),
            ] else ...[
              // SUCCESS: Location granted
              Lottie.asset(
                'assets/lottie/location_success.json', // Optional success animation
                height: 180,
                repeat: false,
              ),
              const SizedBox(height: 20),
              const Text(
                'Location Access Granted!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'You can now see your live location in Dashboard',
                style: TextStyle(fontSize: 16),
              ),
            ],

            const SizedBox(height: 40),

            // RETRY / ENABLE BUTTON
            if (locationVM.position == null)
              ElevatedButton.icon(
                onPressed: _isRequesting ? null : _requestLocationAccess,
                icon: _isRequesting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.refresh),
                label: Text(
                  _isRequesting ? "Please wait..." : "Retry Location Access",
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 8,
                ),
              ),

            const SizedBox(height: 50),

            // Home Title
            const Text(
              'Home Screen',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 40),

            // Dark Mode Toggle
            Card(
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SwitchListTile(
                secondary: Icon(
                  themeVM.isDark ? Icons.dark_mode : Icons.light_mode,
                  color: Colors.deepPurple,
                ),
                title: const Text('Dark Mode', style: TextStyle(fontSize: 18)),
                subtitle: Text(themeVM.isDark ? "On" : "Off"),
                value: themeVM.isDark,
                onChanged: (value) => themeVM.toggleTheme(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
