import 'package:flutter/material.dart';
import '../models/team.dart';
import '../models/user.dart';
import '../models/match_explanation.dart';
import '../services/mock_data_service.dart';

class RecommendationProvider with ChangeNotifier {
  List<Team> _recommendedTeams = [];
  List<User> _recommendedMembers = [];
  Map<String, MatchExplanation> _matchExplanations = {};

  List<Team> get recommendedTeams => _recommendedTeams;
  List<User> get recommendedMembers => _recommendedMembers;

  void loadRecommendations(String eventId) {
    _recommendedTeams = MockDataService.getSampleTeams(eventId);
    _recommendedMembers = MockDataService.getSampleUsers();
    _generateMatchExplanations();
    notifyListeners();
  }

  void _generateMatchExplanations() {
    for (var team in _recommendedTeams) {
      _matchExplanations['team_${team.id}'] = MatchExplanation(
        skillMatch: team.matchPercentage * 0.9,
        availabilityMatch: team.matchPercentage * 0.95,
        commitmentMatch: team.matchPercentage * 0.85,
        overallMatch: team.matchPercentage,
        matchingSkills: team.roleSlots
            .expand((slot) => slot.requiredSkills.map((s) => s.name))
            .take(3)
            .toList(),
        missingSkills: [],
        availabilityOverlap: '5-6 hours/day overlap',
        commitmentAlignment: 'High commitment match',
      );
    }

    for (var user in _recommendedMembers) {
      _matchExplanations['user_${user.id}'] = MatchExplanation(
        skillMatch: 85.0,
        availabilityMatch: 90.0,
        commitmentMatch: 80.0,
        overallMatch: 85.0,
        matchingSkills: user.skills.take(3).map((s) => s.name).toList(),
        missingSkills: [],
        availabilityOverlap: '${user.availabilityHours.toInt()} hours/day available',
        commitmentAlignment: '${user.commitmentLevel} commitment level',
      );
    }
  }

  MatchExplanation? getMatchExplanation(String id) {
    return _matchExplanations[id];
  }
}
