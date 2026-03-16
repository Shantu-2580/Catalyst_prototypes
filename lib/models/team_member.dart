import 'user.dart';

class TeamMember {
  final User user;
  final String roleId;
  final double matchPercentage;
  final String status;

  const TeamMember({
    required this.user,
    required this.roleId,
    required this.matchPercentage,
    required this.status,
  });

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      roleId: json['role_id'] as String,
      matchPercentage: (json['match_percentage'] as num).toDouble(),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'role_id': roleId,
      'match_percentage': matchPercentage,
      'status': status,
    };
  }
}
