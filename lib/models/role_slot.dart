import 'skill.dart';

class RoleSlot {
  final String id;
  final String title;
  final List<Skill> requiredSkills;
  final String minCommitment;
  final bool filled;
  final String? filledByUserId;

  const RoleSlot({
    required this.id,
    required this.title,
    required this.requiredSkills,
    required this.minCommitment,
    this.filled = false,
    this.filledByUserId,
  });

  factory RoleSlot.fromJson(Map<String, dynamic> json) {
    return RoleSlot(
      id: json['id'] as String,
      title: json['title'] as String,
      requiredSkills: (json['required_skills'] as List)
          .map((s) => Skill.fromJson(s as Map<String, dynamic>))
          .toList(),
      minCommitment: json['min_commitment'] as String,
      filled: json['filled'] as bool? ?? false,
      filledByUserId: json['filled_by_user_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'required_skills': requiredSkills.map((s) => s.toJson()).toList(),
      'min_commitment': minCommitment,
      'filled': filled,
      'filled_by_user_id': filledByUserId,
    };
  }

  RoleSlot copyWith({
    String? id,
    String? title,
    List<Skill>? requiredSkills,
    String? minCommitment,
    bool? filled,
    String? filledByUserId,
  }) {
    return RoleSlot(
      id: id ?? this.id,
      title: title ?? this.title,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      minCommitment: minCommitment ?? this.minCommitment,
      filled: filled ?? this.filled,
      filledByUserId: filledByUserId ?? this.filledByUserId,
    );
  }
}
