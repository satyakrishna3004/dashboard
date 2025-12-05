// lib/viewmodels/auth_viewmodel.dart
import 'package:dashboard/models/user_model.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthViewModel extends ChangeNotifier {
  final SharedPreferences prefs;
  UserModel? _user;

  UserModel? get user => _user;

  AuthViewModel(this.prefs);

  void login(String email, String password) {
    // Fake login
    _user = UserModel(name: 'User', email: email, phone: '1234567890');
    notifyListeners();
  }

  void register(String name, String email, String phone, String password) {
    // Fake register
    _user = UserModel(name: name, email: email, phone: phone);
    notifyListeners();
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}
