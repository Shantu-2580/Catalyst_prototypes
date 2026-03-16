import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/skill.dart';

class UserProvider with ChangeNotifier {
  User? _currentUser;
  List<Skill> _selectedSkills = [];
  double _availabilityHours = 4.0;
  String _commitmentLevel = 'Medium';
  String? _githubUsername;

  User? get currentUser => _currentUser;
  List<Skill> get selectedSkills => _selectedSkills;
  double get availabilityHours => _availabilityHours;
  String get commitmentLevel => _commitmentLevel;
  String? get githubUsername => _githubUsername;

  void toggleSkill(Skill skill) {
    if (_selectedSkills.contains(skill)) {
      _selectedSkills.remove(skill);
    } else {
      _selectedSkills.add(skill);
    }
    notifyListeners();
  }

  void setAvailability(double hours) {
    _availabilityHours = hours;
    notifyListeners();
  }

  void setCommitment(String level) {
    _commitmentLevel = level;
    notifyListeners();
  }

  void setGithubUsername(String? username) {
    _githubUsername = username;
    notifyListeners();
  }

  Future<void> saveProfile(String userId, String email, String name) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = User(
      id: userId,
      email: email,
      name: name,
      skills: List.from(_selectedSkills),
      availabilityHours: _availabilityHours,
      commitmentLevel: _commitmentLevel,
      githubUsername: _githubUsername,
    );
    notifyListeners();
  }

  void updateUser(User user) {
    _currentUser = user;
    _selectedSkills = List.from(user.skills);
    _availabilityHours = user.availabilityHours;
    _commitmentLevel = user.commitmentLevel;
    _githubUsername = user.githubUsername;
    notifyListeners();
  }
}
