import 'package:catalyst_backend/catalyst_backend.dart';

import '../models/analytics_summary.dart';
import '../models/event.dart';
import '../models/match_explanation.dart';
import '../models/role_slot.dart';
import '../models/skill.dart';
import '../models/team.dart';
import '../models/user.dart';

class AuthResult {
  final String userId;
  final String email;
  final String name;

  const AuthResult({
    required this.userId,
    required this.email,
    required this.name,
  });
}

class DashboardPayload {
  final List<Team> teams;
  final List<User> members;
  final AnalyticsSummary analytics;
  final Map<String, MatchExplanation> explanations;

  const DashboardPayload({
    required this.teams,
    required this.members,
    required this.analytics,
    required this.explanations,
  });
}

class AppRepository {
  AppRepository._();

  static final AppRepository instance = AppRepository._();
  final CatalystBackend _backend = CatalystBackend.instance;

  Future<List<Skill>> getAvailableSkills() async {
    final response = await _backend.listSkills();
    return response.map(Skill.fromJson).toList();
  }

  Future<List<Event>> getEvents() async {
    final response = await _backend.listEvents();
    return response.map(Event.fromJson).toList();
  }

  Future<AuthResult> login(String email, String password) async {
    final response = await _backend.login(email: email, password: password);
    return AuthResult(
      userId: response['user_id'] as String,
      email: response['email'] as String,
      name: response['name'] as String,
    );
  }

  Future<AuthResult> register(
    String email,
    String password,
    String name,
  ) async {
    final response = await _backend.register(
      email: email,
      password: password,
      name: name,
    );
    return AuthResult(
      userId: response['user_id'] as String,
      email: response['email'] as String,
      name: response['name'] as String,
    );
  }

  Future<User> saveProfile({
    required String userId,
    required String email,
    required String name,
    required List<Skill> skills,
    required double availabilityHours,
    required String commitmentLevel,
    required String gender,
    String? githubUsername,
  }) async {
    final response = await _backend.saveUserProfile(
      userId: userId,
      email: email,
      name: name,
      skills: skills.map((skill) => skill.toJson()).toList(),
      availabilityHours: availabilityHours,
      commitmentLevel: commitmentLevel,
      gender: gender,
      githubUsername: githubUsername,
    );
    return User.fromJson(response);
  }

  Future<DashboardPayload> loadDashboard({
    required String eventId,
    String? userId,
    String? commitmentFilter,
    String? skillCategoryFilter,
    int requiredFemaleMembers = 0,
  }) async {
    final response = await _backend.fetchDashboard(
      eventId: eventId,
      userId: userId,
      commitmentFilter: commitmentFilter,
      skillCategoryFilter: skillCategoryFilter,
      requiredFemaleMembers: requiredFemaleMembers,
    );

    final explanationsJson = response['explanations'] as Map<String, dynamic>;
    return DashboardPayload(
      teams: (response['teams'] as List)
          .map((item) => Team.fromJson(item as Map<String, dynamic>))
          .toList(),
      members: (response['members'] as List)
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList(),
      analytics: AnalyticsSummary.fromJson(
        response['analytics'] as Map<String, dynamic>,
      ),
      explanations: explanationsJson.map(
        (key, value) => MapEntry(
          key,
          MatchExplanation.fromJson(value as Map<String, dynamic>),
        ),
      ),
    );
  }

  Future<Team> createTeam({
    required String eventId,
    required String leaderId,
    required String name,
    required int requiredFemaleMembers,
    required List<RoleSlot> roleSlots,
  }) async {
    final response = await _backend.createTeam(
      eventId: eventId,
      leaderId: leaderId,
      name: name,
      requiredFemaleMembers: requiredFemaleMembers,
      roleSlots: roleSlots.map((slot) => slot.toJson()).toList(),
    );
    return Team.fromJson(response);
  }

  Future<Team> joinTeam({
    required String teamId,
    required String userId,
  }) async {
    final response = await _backend.joinTeam(teamId: teamId, userId: userId);
    return Team.fromJson(response);
  }

  Future<Team?> getMyTeam(String userId) async {
    final response = await _backend.getMyTeam(userId);
    if (response == null) {
      return null;
    }
    return Team.fromJson(response);
  }

  Future<List<Map<String, dynamic>>> getJoinRequests(String teamId) {
    return _backend.getJoinRequests(teamId);
  }

  Future<void> updateJoinRequestStatus({
    required String teamId,
    required String requestId,
    required String status,
  }) {
    return _backend.updateJoinRequestStatus(
      teamId: teamId,
      requestId: requestId,
      status: status,
    );
  }
}
