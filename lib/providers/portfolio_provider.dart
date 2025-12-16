import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/experience.dart';
import '../models/education.dart';
import '../services/database_helper.dart';

class PortfolioProvider with ChangeNotifier {
  List<Experience> _experiences = [];
  List<Education> _educations = [];
  bool _isLoading = false;

  List<Experience> get experiences => _experiences;
  List<Education> get educations => _educations;
  bool get isLoading => _isLoading;

  Future<void> loadPortfolioData(int userId) async {
    _isLoading = true;
    notifyListeners();

    _experiences = await DatabaseHelper.instance.getExperience(userId);
    _educations = await DatabaseHelper.instance.getEducation(userId);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateBasicInfo(User user) async {
    await DatabaseHelper.instance.updateUser(user);
    // You might want to reload the user in AuthProvider or handle it here if passed
    notifyListeners();
  }

  Future<void> saveExperiences(
    int userId,
    List<Experience> newExperiences,
  ) async {
    await DatabaseHelper.instance.replaceExperiences(userId, newExperiences);
    await loadPortfolioData(userId);
  }

  Future<void> saveEducations(int userId, List<Education> newEducations) async {
    await DatabaseHelper.instance.replaceEducations(userId, newEducations);
    await loadPortfolioData(userId);
  }
}
