import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/models.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool get isLoggedIn => _currentUser != null;
  User? get currentUser => _currentUser;

  Future<void> login(String name, String phone, String location) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = DateTime.now().millisecondsSinceEpoch.toString();
    _currentUser = User(
      id: userId,
      name: name,
      phone: phone,
      location: location,
    );
    await prefs.setString('user', userToJson(_currentUser!));
    notifyListeners();
  }

  Future<void> signup(String name, String phone, String location) async {
    await login(name, phone, location);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    _currentUser = null;
    notifyListeners();
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson != null) {
      _currentUser = userFromJson(userJson);
      notifyListeners();
    }
  }

  void toggleRescueTeam() {
    if (_currentUser != null) {
      _currentUser =
          _currentUser!.copyWith(isRescueTeam: !_currentUser!.isRescueTeam);
      _persistUser();
    }
  }

  Future<void> _persistUser() async {
    if (_currentUser == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', userToJson(_currentUser!));
    notifyListeners();
  }

  String userToJson(User user) => jsonEncode(user.toJson());

  User userFromJson(String json) {
    return User.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }
}
