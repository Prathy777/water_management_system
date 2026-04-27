import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  static const String _userKey = 'logged_in_user';
  UserModel? _currentUser;
  bool _isLoading = true;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == 'admin';

  final List<UserModel> _mockUsers = [
    UserModel(id: 'admin', username: 'admin', password: 'admin123', role: 'admin'),
    UserModel(id: '1', username: 'userA', password: 'user123', role: 'user', assignedWing: 'Wing A'),
    UserModel(id: '2', username: 'userB', password: 'user123', role: 'user', assignedWing: 'Wing B'),
    UserModel(id: '3', username: 'userC', password: 'user123', role: 'user', assignedWing: 'Wing C'),
    UserModel(id: '4', username: 'userD', password: 'user123', role: 'user', assignedWing: 'Wing D'),
    UserModel(id: '5', username: 'userE', password: 'user123', role: 'user', assignedWing: 'Wing E'),
    UserModel(id: '6', username: 'userF', password: 'user123', role: 'user', assignedWing: 'Wing F'),
  ];

  AuthProvider() {
    _initAuth();
  }

  Future<void> _initAuth() async {
    _isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      _currentUser = UserModel.fromJson(jsonDecode(userData));
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    try {
      final user = _mockUsers.firstWhere(
        (u) => u.username == username && u.password == password,
      );
      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(user.toJson()));
      notifyListeners();
      return true;
    } catch (e) {
      return false; // User not found
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    notifyListeners();
  }
}
