import 'role_slot.dart';
import 'team_member.dart';

class Team {
  final String id;
  final String name;
  final String eventId;
  final String leaderId;
  final List<RoleSlot> roleSlots;
  final List<TeamMember> members;
  final double matchPercentage;

  const Team({
    required this.id,
    required this.name,
    required this.eventId,
    required this.leaderId,
    required this.roleSlots,
    required this.members,
    required this.matchPercentage,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'] as String,
      name: json['name'] as String,
      eventId: json['event_id'] as String,
      leaderId: json['leader_id'] as String,
      roleSlots: (json['role_slots'] as List)
          .map((r) => RoleSlot.fromJson(r as Map<String, dynamic>))
          .toList(),
      members: (json['members'] as List)
          .map((m) => TeamMember.fromJson(m as Map<String, dynamic>))
          .toList(),
      matchPercentage: (json['match_percentage'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'event_id': eventId,
      'leader_id': leaderId,
      'role_slots': roleSlots.map((r) => r.toJson()).toList(),
      'members': members.map((m) => m.toJson()).toList(),
      'match_percentage': matchPercentage,
    };
  }

  int get openSlots => roleSlots.where((slot) => !slot.filled).length;
}
