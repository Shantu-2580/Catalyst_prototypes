import 'skill.dart';

class User {
  final String id;
  final String email;
  final String name;
  final List<Skill> skills;
  final double availabilityHours;
  final String commitmentLevel;
  final String? githubUsername;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.skills,
    required this.availabilityHours,
    required this.commitmentLevel,
    this.githubUsername,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      skills: (json['skills'] as List)
          .map((s) => Skill.fromJson(s as Map<String, dynamic>))
          .toList(),
      availabilityHours: (json['availability_hours'] as num).toDouble(),
      commitmentLevel: json['commitment_level'] as String,
      githubUsername: json['github_username'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'skills': skills.map((s) => s.toJson()).toList(),
      'availability_hours': availabilityHours,
      'commitment_level': commitmentLevel,
      'github_username': githubUsername,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? name,
    List<Skill>? skills,
    double? availabilityHours,
    String? commitmentLevel,
    String? githubUsername,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      skills: skills ?? this.skills,
      availabilityHours: availabilityHours ?? this.availabilityHours,
      commitmentLevel: commitmentLevel ?? this.commitmentLevel,
      githubUsername: githubUsername ?? this.githubUsername,
    );
  }
}
