import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/database_helper.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await DatabaseHelper.instance.getUserByEmail(email);
      if (user != null && user.password == password) {
        _currentUser = user;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print(e);
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(User user) async {
    _isLoading = true;
    notifyListeners();

    try {
      final existingUser = await DatabaseHelper.instance.getUserByEmail(
        user.email,
      );
      if (existingUser != null) {
        _isLoading = false;
        notifyListeners();
        return false; // Email already exists
      }

      await DatabaseHelper.instance.createUser(user);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
