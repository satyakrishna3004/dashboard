// lib/viewmodels/theme_viewmodel.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeViewModel extends ChangeNotifier {
  final SharedPreferences prefs;
  bool _isDark = false;

  bool get isDark => _isDark;

  ThemeViewModel(this.prefs) {
    _isDark = prefs.getBool('isDark') ?? false;
  }

  void toggleTheme() {
    _isDark = !_isDark;
    prefs.setBool('isDark', _isDark);
    notifyListeners();
  }
}
