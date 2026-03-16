import 'dart:async';
import 'dart:math';

class CatalystBackend {
  CatalystBackend._() {
    _seed();
  }

  static final CatalystBackend instance = CatalystBackend._();

  final List<Map<String, dynamic>> _skills = [];
  final List<Map<String, dynamic>> _events = [];
  final Map<String, Map<String, dynamic>> _usersById = {};
  final Map<String, Map<String, dynamic>> _teamsById = {};
  final Map<String, List<Map<String, dynamic>>> _joinRequestsByTeamId = {};

  Future<void> _delay() {
    return Future<void>.delayed(const Duration(milliseconds: 180));
  }

  Future<List<Map<String, dynamic>>> listSkills() async {
    await _delay();
    return _cloneList(_skills);
  }

  Future<List<Map<String, dynamic>>> listEvents() async {
    await _delay();
    return _cloneList(_events);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    await _delay();
    final existingUser =
        _usersById.values.cast<Map<String, dynamic>?>().firstWhere(
              (user) => user?['email'] == email,
              orElse: () => null,
            );

    if (existingUser != null) {
      return {
        'user_id': existingUser['id'],
        'email': existingUser['email'],
        'name': existingUser['name'],
      };
    }

    final userId = 'user_${email.split('@').first.toLowerCase()}';
    final user = _defaultUser(userId: userId, email: email, name: 'New User');
    _usersById[userId] = user;
    return {
      'user_id': userId,
      'email': email,
      'name': user['name'],
    };
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
  }) async {
    await _delay();
    final userId = 'user_${email.split('@').first.toLowerCase()}';
    final user = _defaultUser(userId: userId, email: email, name: name);
    _usersById[userId] = user;
    return {
      'user_id': userId,
      'email': email,
      'name': name,
    };
  }

  Future<Map<String, dynamic>> saveUserProfile({
    required String userId,
    required String email,
    required String name,
    required List<Map<String, dynamic>> skills,
    required double availabilityHours,
    required String commitmentLevel,
    required String gender,
    String? githubUsername,
  }) async {
    await _delay();
    final updated = {
      'id': userId,
      'email': email,
      'name': name,
      'skills': _cloneList(skills),
      'availability_hours': availabilityHours,
      'commitment_level': commitmentLevel,
      'gender': gender,
      'github_username': githubUsername,
    };
    _usersById[userId] = updated;
    return _cloneMap(updated);
  }

  Future<Map<String, dynamic>> fetchDashboard({
    required String eventId,
    String? userId,
    String? commitmentFilter,
    String? skillCategoryFilter,
    int requiredFemaleMembers = 0,
  }) async {
    await _delay();
    final currentUser = userId == null ? null : _usersById[userId];
    final teams = _teamsById.values
        .where((team) => team['event_id'] == eventId)
        .map(_cloneMap)
        .toList();
    final filteredTeams = teams.where((team) {
      if (requiredFemaleMembers > 0 &&
          (team['required_female_members'] as int? ?? 0) <
              requiredFemaleMembers) {
        return false;
      }

      if (commitmentFilter != null && commitmentFilter != 'Any') {
        final slots = (team['role_slots'] as List).cast<Map<String, dynamic>>();
        final matchesCommitment = slots.any(
          (slot) => slot['min_commitment'] == commitmentFilter,
        );
        if (!matchesCommitment) {
          return false;
        }
      }

      if (skillCategoryFilter != null && skillCategoryFilter != 'All') {
        final slots = (team['role_slots'] as List).cast<Map<String, dynamic>>();
        final matchesCategory = slots.any((slot) {
          final requiredSkills =
              (slot['required_skills'] as List).cast<Map<String, dynamic>>();
          return requiredSkills
              .any((skill) => skill['category'] == skillCategoryFilter);
        });
        if (!matchesCategory) {
          return false;
        }
      }

      return true;
    }).toList();

    final scoredTeams = filteredTeams.map((team) {
      final score = _scoreTeam(team, currentUser);
      team['match_percentage'] = score;
      return team;
    }).toList()
      ..sort(
        (left, right) => (right['match_percentage'] as double)
            .compareTo(left['match_percentage'] as double),
      );

    final candidateMembers = _usersById.values
        .where((user) => user['id'] != userId)
        .map(_cloneMap)
        .where((user) {
      if (requiredFemaleMembers > 0 && user['gender'] != 'Female') {
        return false;
      }

      if (commitmentFilter != null &&
          commitmentFilter != 'Any' &&
          user['commitment_level'] != commitmentFilter) {
        return false;
      }

      if (skillCategoryFilter != null && skillCategoryFilter != 'All') {
        final skills = (user['skills'] as List).cast<Map<String, dynamic>>();
        return skills.any((skill) => skill['category'] == skillCategoryFilter);
      }

      return true;
    }).toList();

    final scoredMembers = candidateMembers.map((member) {
      member['match_percentage'] = _scoreMember(member, currentUser);
      return member;
    }).toList()
      ..sort(
        (left, right) => (right['match_percentage'] as double)
            .compareTo(left['match_percentage'] as double),
      );

    final explanations = <String, Map<String, dynamic>>{};
    for (final team in scoredTeams) {
      explanations['team_${team['id']}'] =
          _buildTeamExplanation(team, currentUser);
    }
    for (final member in scoredMembers) {
      explanations['user_${member['id']}'] =
          _buildMemberExplanation(member, currentUser);
    }

    return {
      'teams': scoredTeams,
      'members': scoredMembers.take(6).toList(),
      'analytics': _buildAnalytics(scoredTeams, eventId),
      'explanations': explanations,
    };
  }

  Future<Map<String, dynamic>> createTeam({
    required String eventId,
    required String leaderId,
    required String name,
    required int requiredFemaleMembers,
    required List<Map<String, dynamic>> roleSlots,
  }) async {
    await _delay();
    final leader = _usersById[leaderId];
    final teamId = 'team_${DateTime.now().millisecondsSinceEpoch}';
    final primaryMember = leader == null
        ? <Map<String, dynamic>>[]
        : [
            {
              'user': _cloneMap(leader),
              'role_id': roleSlots.firstOrNull?['id'] ?? 'lead_slot',
              'match_percentage': 100.0,
              'status': 'accepted',
            },
          ];

    final team = {
      'id': teamId,
      'name': name,
      'event_id': eventId,
      'leader_id': leaderId,
      'required_female_members': requiredFemaleMembers,
      'role_slots': _cloneList(roleSlots),
      'members': primaryMember,
      'match_percentage': 100.0,
    };

    _teamsById[teamId] = team;
    _joinRequestsByTeamId[teamId] = _generateJoinRequests(team);
    return _cloneMap(team);
  }

  Future<Map<String, dynamic>> joinTeam({
    required String teamId,
    required String userId,
  }) async {
    await _delay();
    final team = _teamsById[teamId];
    final user = _usersById[userId];
    if (team == null || user == null) {
      throw StateError('Team or user not found');
    }

    final members = (team['members'] as List).cast<Map<String, dynamic>>();
    final slots = (team['role_slots'] as List).cast<Map<String, dynamic>>();
    final openSlot = slots.cast<Map<String, dynamic>?>().firstWhere(
          (slot) => slot?['filled'] != true,
          orElse: () => null,
        );

    if (openSlot != null) {
      openSlot['filled'] = true;
      openSlot['filled_by_user_id'] = userId;
      members.add({
        'user': _cloneMap(user),
        'role_id': openSlot['id'],
        'match_percentage': _scoreMember(user, user),
        'status': 'accepted',
      });
    }

    _joinRequestsByTeamId[teamId] = [];
    return _cloneMap(team);
  }

  Future<Map<String, dynamic>?> getMyTeam(String userId) async {
    await _delay();
    for (final team in _teamsById.values) {
      if (team['leader_id'] == userId) {
        return _cloneMap(team);
      }

      final members = (team['members'] as List).cast<Map<String, dynamic>>();
      final isMember = members.any((member) {
        final user = member['user'] as Map<String, dynamic>;
        return user['id'] == userId;
      });
      if (isMember) {
        return _cloneMap(team);
      }
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getJoinRequests(String teamId) async {
    await _delay();
    final requests =
        _joinRequestsByTeamId[teamId] ?? const <Map<String, dynamic>>[];
    return _cloneList(requests);
  }

  Future<void> updateJoinRequestStatus({
    required String teamId,
    required String requestId,
    required String status,
  }) async {
    await _delay();
    final requests = _joinRequestsByTeamId[teamId];
    if (requests == null) {
      return;
    }

    final request = requests.cast<Map<String, dynamic>?>().firstWhere(
          (item) => item?['id'] == requestId,
          orElse: () => null,
        );

    if (request == null) {
      return;
    }

    if (status == 'accepted') {
      final team = _teamsById[teamId];
      if (team != null) {
        final user = _usersById[request['user_id']];
        final slots = (team['role_slots'] as List).cast<Map<String, dynamic>>();
        final matchingSlot = slots.cast<Map<String, dynamic>?>().firstWhere(
              (slot) =>
                  slot?['title'] == request['role_title'] &&
                  slot?['filled'] != true,
              orElse: () => null,
            );

        if (user != null && matchingSlot != null) {
          matchingSlot['filled'] = true;
          matchingSlot['filled_by_user_id'] = user['id'];
          (team['members'] as List).add({
            'user': _cloneMap(user),
            'role_id': matchingSlot['id'],
            'match_percentage': request['match_percentage'],
            'status': 'accepted',
          });
        }
      }
    }

    requests.removeWhere((item) => item['id'] == requestId);
  }

  Map<String, dynamic> _buildAnalytics(
      List<Map<String, dynamic>> teams, String eventId) {
    final totalUsers = _usersById.length;
    final totalTeams =
        _teamsById.values.where((team) => team['event_id'] == eventId).length;
    final femaleUsers =
        _usersById.values.where((user) => user['gender'] == 'Female').length;
    final maleUsers =
        _usersById.values.where((user) => user['gender'] == 'Male').length;
    final averageMatch = teams.isEmpty
        ? 0.0
        : teams
                .map((team) => team['match_percentage'] as double)
                .reduce((left, right) => left + right) /
            teams.length;

    return {
      'total_users': totalUsers,
      'total_teams': totalTeams,
      'average_match_score': averageMatch,
      'female_users': femaleUsers,
      'male_users': maleUsers,
    };
  }

  Map<String, dynamic> _buildTeamExplanation(
    Map<String, dynamic> team,
    Map<String, dynamic>? user,
  ) {
    final requiredSkills =
        ((team['role_slots'] as List).cast<Map<String, dynamic>>())
            .expand((slot) =>
                (slot['required_skills'] as List).cast<Map<String, dynamic>>())
            .map((skill) => skill['name'] as String)
            .toSet()
            .toList();
    final userSkills = user == null
        ? <String>[]
        : ((user['skills'] as List).cast<Map<String, dynamic>>())
            .map((skill) => skill['name'] as String)
            .toList();
    final matchingSkills = requiredSkills.where(userSkills.contains).toList();
    final missingSkills = requiredSkills
        .where((skill) => !userSkills.contains(skill))
        .take(3)
        .toList();
    final overall = (team['match_percentage'] as double).clamp(0.0, 100.0);

    return {
      'skill_match': max(35.0, matchingSkills.length * 24.0),
      'availability_match': _availabilityScore(user),
      'commitment_match': _commitmentScoreForTeam(team, user),
      'overall_match': overall,
      'matching_skills': matchingSkills.take(4).toList(),
      'missing_skills': missingSkills,
      'availability_overlap':
          '${user?['availability_hours']?.round() ?? 4} hours/day overlap potential',
      'commitment_alignment': user == null
          ? 'Profile incomplete'
          : '${user['commitment_level']} commitment aligns with open roles',
    };
  }

  Map<String, dynamic> _buildMemberExplanation(
    Map<String, dynamic> member,
    Map<String, dynamic>? user,
  ) {
    final memberSkills =
        ((member['skills'] as List).cast<Map<String, dynamic>>())
            .map((skill) => skill['name'] as String)
            .toList();
    final userSkills = user == null
        ? <String>[]
        : ((user['skills'] as List).cast<Map<String, dynamic>>())
            .map((skill) => skill['name'] as String)
            .toList();
    final matchingSkills = memberSkills.where(userSkills.contains).toList();
    return {
      'skill_match': max(30.0, matchingSkills.length * 22.0),
      'availability_match': min(
          100.0,
          100 -
              ((member['availability_hours'] as double) -
                          ((user?['availability_hours'] as double?) ?? 4.0))
                      .abs() *
                  10),
      'commitment_match':
          member['commitment_level'] == user?['commitment_level'] ? 96.0 : 74.0,
      'overall_match': member['match_percentage'],
      'matching_skills': matchingSkills.take(4).toList(),
      'missing_skills': memberSkills
          .where((skill) => !userSkills.contains(skill))
          .take(3)
          .toList(),
      'availability_overlap':
          '${member['availability_hours'].round()} hours/day available',
      'commitment_alignment': '${member['commitment_level']} commitment level',
    };
  }

  double _scoreTeam(Map<String, dynamic> team, Map<String, dynamic>? user) {
    final userSkills = user == null
        ? <String>{}
        : ((user['skills'] as List).cast<Map<String, dynamic>>())
            .map((skill) => skill['name'] as String)
            .toSet();
    final teamSkills =
        ((team['role_slots'] as List).cast<Map<String, dynamic>>())
            .expand((slot) =>
                (slot['required_skills'] as List).cast<Map<String, dynamic>>())
            .map((skill) => skill['name'] as String)
            .toSet();
    final overlap = userSkills.intersection(teamSkills).length;
    final skillScore =
        teamSkills.isEmpty ? 0.0 : overlap / teamSkills.length * 55;
    final availability = _availabilityScore(user) * 0.25;
    final commitment = _commitmentScoreForTeam(team, user) * 0.20;
    return (25 + skillScore + availability + commitment).clamp(0.0, 100.0);
  }

  double _scoreMember(Map<String, dynamic> member, Map<String, dynamic>? user) {
    final memberSkills =
        ((member['skills'] as List).cast<Map<String, dynamic>>())
            .map((skill) => skill['name'] as String)
            .toSet();
    final userSkills = user == null
        ? <String>{}
        : ((user['skills'] as List).cast<Map<String, dynamic>>())
            .map((skill) => skill['name'] as String)
            .toSet();
    final overlap = userSkills.intersection(memberSkills).length;
    final skillScore =
        memberSkills.isEmpty ? 0.0 : overlap / memberSkills.length * 60;
    final availabilityDelta = ((member['availability_hours'] as double) -
            ((user?['availability_hours'] as double?) ?? 4.0))
        .abs();
    final availability = max(0.0, 20 - availabilityDelta * 4);
    final commitment =
        member['commitment_level'] == user?['commitment_level'] ? 20.0 : 12.0;
    return (30 + skillScore + availability + commitment).clamp(0.0, 100.0);
  }

  double _availabilityScore(Map<String, dynamic>? user) {
    final hours = (user?['availability_hours'] as double?) ?? 4.0;
    return min(100.0, 55 + hours * 5);
  }

  double _commitmentScoreForTeam(
      Map<String, dynamic> team, Map<String, dynamic>? user) {
    final userCommitment = user?['commitment_level'] as String?;
    if (userCommitment == null) {
      return 72.0;
    }
    final slots = (team['role_slots'] as List).cast<Map<String, dynamic>>();
    final commitments =
        slots.map((slot) => slot['min_commitment'] as String).toSet();
    return commitments.contains(userCommitment) ? 94.0 : 76.0;
  }

  List<Map<String, dynamic>> _generateJoinRequests(Map<String, dynamic> team) {
    final requests = <Map<String, dynamic>>[];
    final openSlots =
        ((team['role_slots'] as List).cast<Map<String, dynamic>>())
            .where((slot) => slot['filled'] != true)
            .toList();

    for (final slot in openSlots.take(2)) {
      final candidate = _usersById.values.firstWhere(
        (user) => user['id'] != team['leader_id'],
      );
      requests.add({
        'id': 'req_${team['id']}_${slot['id']}',
        'user_id': candidate['id'],
        'user_name': candidate['name'],
        'role_title': slot['title'],
        'match_percentage': _scoreMember(candidate, candidate),
      });
    }

    return requests;
  }

  Map<String, dynamic> _defaultUser({
    required String userId,
    required String email,
    required String name,
  }) {
    return {
      'id': userId,
      'email': email,
      'name': name,
      'skills': <Map<String, dynamic>>[],
      'availability_hours': 4.0,
      'commitment_level': 'Medium',
      'gender': 'Prefer not to say',
      'github_username': null,
    };
  }

  void _seed() {
    _skills
      ..clear()
      ..addAll([
        {'id': '1', 'name': 'Flutter', 'category': 'Frontend'},
        {'id': '2', 'name': 'React', 'category': 'Frontend'},
        {'id': '3', 'name': 'Python', 'category': 'Backend'},
        {'id': '4', 'name': 'FastAPI', 'category': 'Backend'},
        {'id': '5', 'name': 'Node.js', 'category': 'Backend'},
        {'id': '6', 'name': 'PostgreSQL', 'category': 'Database'},
        {'id': '7', 'name': 'Supabase', 'category': 'Database'},
        {'id': '8', 'name': 'UI/UX Design', 'category': 'Design'},
        {'id': '9', 'name': 'Machine Learning', 'category': 'AI/ML'},
        {'id': '10', 'name': 'DevOps', 'category': 'Infrastructure'},
        {'id': '11', 'name': 'Figma', 'category': 'Design'},
        {'id': '12', 'name': 'TypeScript', 'category': 'Frontend'},
      ]);

    _events
      ..clear()
      ..addAll([
        {
          'id': 'evt1',
          'name': 'TechHack 2026',
          'description':
              'Annual technology hackathon focused on transparent team formation.',
          'start_date': DateTime(2026, 4, 18).toIso8601String(),
          'end_date': DateTime(2026, 4, 20).toIso8601String(),
          'location': 'Bengaluru',
        },
        {
          'id': 'evt2',
          'name': 'AI Innovation Sprint',
          'description':
              'Build AI-first products with verified delivery commitments.',
          'start_date': DateTime(2026, 5, 2).toIso8601String(),
          'end_date': DateTime(2026, 5, 4).toIso8601String(),
          'location': 'Hyderabad',
        },
        {
          'id': 'evt3',
          'name': 'Civic Stack Jam',
          'description':
              'Prototype public-interest tools with strong role fit and fast collaboration.',
          'start_date': DateTime(2026, 6, 12).toIso8601String(),
          'end_date': DateTime(2026, 6, 14).toIso8601String(),
          'location': 'Pune',
        },
      ]);

    _usersById
      ..clear()
      ..addAll({
        'user_alex': {
          'id': 'user_alex',
          'email': 'alex@example.com',
          'name': 'Alex Johnson',
          'skills': [_skills[0], _skills[3], _skills[6]],
          'availability_hours': 6.0,
          'commitment_level': 'High',
          'gender': 'Male',
          'github_username': 'alexj',
        },
        'user_sarah': {
          'id': 'user_sarah',
          'email': 'sarah@example.com',
          'name': 'Sarah Chen',
          'skills': [_skills[1], _skills[4], _skills[11]],
          'availability_hours': 5.0,
          'commitment_level': 'Medium',
          'gender': 'Female',
          'github_username': 'sarahc',
        },
        'user_mike': {
          'id': 'user_mike',
          'email': 'mike@example.com',
          'name': 'Mike Rodriguez',
          'skills': [_skills[8], _skills[2], _skills[3]],
          'availability_hours': 7.0,
          'commitment_level': 'High',
          'gender': 'Male',
          'github_username': 'mikez',
        },
        'user_priya': {
          'id': 'user_priya',
          'email': 'priya@example.com',
          'name': 'Priya Nair',
          'skills': [_skills[0], _skills[7], _skills[10]],
          'availability_hours': 6.0,
          'commitment_level': 'High',
          'gender': 'Female',
          'github_username': 'priyanair',
        },
        'user_david': {
          'id': 'user_david',
          'email': 'david@example.com',
          'name': 'David Kim',
          'skills': [_skills[9], _skills[5], _skills[6]],
          'availability_hours': 4.0,
          'commitment_level': 'Medium',
          'gender': 'Male',
          'github_username': 'davidk',
        },
      });

    _teamsById
      ..clear()
      ..addAll({
        'team1': {
          'id': 'team1',
          'name': 'Signal Stack',
          'event_id': 'evt1',
          'leader_id': 'user_alex',
          'required_female_members': 1,
          'role_slots': [
            {
              'id': 'slot1',
              'title': 'Flutter Engineer',
              'required_skills': [_skills[0], _skills[10]],
              'min_commitment': 'High',
              'filled': true,
              'filled_by_user_id': 'user_alex',
            },
            {
              'id': 'slot2',
              'title': 'FastAPI Engineer',
              'required_skills': [_skills[2], _skills[3], _skills[5]],
              'min_commitment': 'High',
              'filled': false,
              'filled_by_user_id': null,
            },
            {
              'id': 'slot3',
              'title': 'Product Designer',
              'required_skills': [_skills[7], _skills[10]],
              'min_commitment': 'Medium',
              'filled': false,
              'filled_by_user_id': null,
            },
          ],
          'members': [
            {
              'user': _cloneMap(_usersById['user_alex']!),
              'role_id': 'slot1',
              'match_percentage': 96.0,
              'status': 'accepted',
            },
          ],
          'match_percentage': 89.0,
        },
        'team2': {
          'id': 'team2',
          'name': 'Blue Orbit',
          'event_id': 'evt1',
          'leader_id': 'user_priya',
          'required_female_members': 2,
          'role_slots': [
            {
              'id': 'slot4',
              'title': 'Frontend Engineer',
              'required_skills': [_skills[1], _skills[11]],
              'min_commitment': 'Medium',
              'filled': false,
              'filled_by_user_id': null,
            },
            {
              'id': 'slot5',
              'title': 'ML Engineer',
              'required_skills': [_skills[8], _skills[2]],
              'min_commitment': 'High',
              'filled': false,
              'filled_by_user_id': null,
            },
          ],
          'members': [
            {
              'user': _cloneMap(_usersById['user_priya']!),
              'role_id': 'lead_slot',
              'match_percentage': 95.0,
              'status': 'accepted',
            },
          ],
          'match_percentage': 84.0,
        },
        'team3': {
          'id': 'team3',
          'name': 'Schema Forge',
          'event_id': 'evt2',
          'leader_id': 'user_david',
          'required_female_members': 0,
          'role_slots': [
            {
              'id': 'slot6',
              'title': 'Database Engineer',
              'required_skills': [_skills[5], _skills[6]],
              'min_commitment': 'Medium',
              'filled': true,
              'filled_by_user_id': 'user_david',
            },
            {
              'id': 'slot7',
              'title': 'Mobile Engineer',
              'required_skills': [_skills[0], _skills[11]],
              'min_commitment': 'High',
              'filled': false,
              'filled_by_user_id': null,
            },
          ],
          'members': [
            {
              'user': _cloneMap(_usersById['user_david']!),
              'role_id': 'slot6',
              'match_percentage': 91.0,
              'status': 'accepted',
            },
          ],
          'match_percentage': 80.0,
        },
      });

    _joinRequestsByTeamId
      ..clear()
      ..addAll({
        'team1': [
          {
            'id': 'req_team1_slot2',
            'user_id': 'user_mike',
            'user_name': 'Mike Rodriguez',
            'role_title': 'FastAPI Engineer',
            'match_percentage': 88.0,
          },
          {
            'id': 'req_team1_slot3',
            'user_id': 'user_sarah',
            'user_name': 'Sarah Chen',
            'role_title': 'Product Designer',
            'match_percentage': 86.0,
          },
        ],
        'team2': [
          {
            'id': 'req_team2_slot4',
            'user_id': 'user_sarah',
            'user_name': 'Sarah Chen',
            'role_title': 'Frontend Engineer',
            'match_percentage': 91.0,
          },
        ],
      });
  }

  List<Map<String, dynamic>> _cloneList(List<Map<String, dynamic>> items) {
    return items.map(_cloneMap).toList();
  }

  Map<String, dynamic> _cloneMap(Map<String, dynamic> input) {
    final cloned = <String, dynamic>{};
    input.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        cloned[key] = _cloneMap(value);
      } else if (value is List) {
        cloned[key] = value.map((item) {
          if (item is Map<String, dynamic>) {
            return _cloneMap(item);
          }
          return item;
        }).toList();
      } else {
        cloned[key] = value;
      }
    });
    return cloned;
  }
}

extension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
