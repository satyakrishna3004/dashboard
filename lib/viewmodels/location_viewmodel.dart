// lib/viewmodels/location_viewmodel.dart
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationViewModel extends ChangeNotifier {
  Position? _position;
  bool _isLocationEnabled = false;

  Position? get position => _position;
  bool get isLocationEnabled => _isLocationEnabled;

  Future<void> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    _isLocationEnabled = serviceEnabled;
    if (serviceEnabled) {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        _position = await Geolocator.getCurrentPosition();
      }
    }
    notifyListeners();
  }
}
