import 'package:flutter/material.dart';
import '../models/team.dart';
import '../models/role_slot.dart';
import '../models/skill.dart';
import '../services/mock_data_service.dart';

class TeamProvider with ChangeNotifier {
  Team? _myTeam;
  List<RoleSlot> _createTeamSlots = [];
  String _teamName = '';

  Team? get myTeam => _myTeam;
  List<RoleSlot> get createTeamSlots => _createTeamSlots;
  String get teamName => _teamName;

  void setTeamName(String name) {
    _teamName = name;
    notifyListeners();
  }

  void addRoleSlot(String title, List<Skill> skills, String minCommitment) {
    final slot = RoleSlot(
      id: 'slot_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      requiredSkills: skills,
      minCommitment: minCommitment,
    );
    _createTeamSlots.add(slot);
    notifyListeners();
  }

  void removeRoleSlot(String slotId) {
    _createTeamSlots.removeWhere((slot) => slot.id == slotId);
    notifyListeners();
  }

  List<Map<String, dynamic>> _joinRequests = [];
  List<Map<String, dynamic>> get joinRequests => _joinRequests;

  Future<void> createTeam(String eventId, String leaderId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    _myTeam = Team(
      id: 'team_${DateTime.now().millisecondsSinceEpoch}',
      name: _teamName,
      eventId: eventId,
      leaderId: leaderId,
      roleSlots: List.from(_createTeamSlots),
      members: [],
      matchPercentage: 100.0,
    );
    
    // Add mock requests
    _joinRequests = [
      {
        'id': 'req1',
        'user_name': 'Alex Johnson',
        'role_title': 'Frontend Developer',
        'match_percentage': 92.0,
      },
      {
        'id': 'req2',
        'user_name': 'Sarah Chen',
        'role_title': 'Backend Developer',
        'match_percentage': 88.0,
      },
    ];
    
    _createTeamSlots = [];
    _teamName = '';
    notifyListeners();
  }

  Future<void> joinTeam(Team team) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _myTeam = team;
    _joinRequests = [];
    notifyListeners();
  }

  void acceptRequest(String requestId) {
    _joinRequests.removeWhere((req) => req['id'] == requestId);
    notifyListeners();
  }

  void rejectRequest(String requestId) {
    _joinRequests.removeWhere((req) => req['id'] == requestId);
    notifyListeners();
  }

  void clearTeam() {
    _myTeam = null;
    notifyListeners();
  }
}
