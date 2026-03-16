class MatchExplanation {
  final double skillMatch;
  final double availabilityMatch;
  final double commitmentMatch;
  final double overallMatch;
  final List<String> matchingSkills;
  final List<String> missingSkills;
  final String availabilityOverlap;
  final String commitmentAlignment;

  const MatchExplanation({
    required this.skillMatch,
    required this.availabilityMatch,
    required this.commitmentMatch,
    required this.overallMatch,
    required this.matchingSkills,
    required this.missingSkills,
    required this.availabilityOverlap,
    required this.commitmentAlignment,
  });

  factory MatchExplanation.fromJson(Map<String, dynamic> json) {
    return MatchExplanation(
      skillMatch: (json['skill_match'] as num).toDouble(),
      availabilityMatch: (json['availability_match'] as num).toDouble(),
      commitmentMatch: (json['commitment_match'] as num).toDouble(),
      overallMatch: (json['overall_match'] as num).toDouble(),
      matchingSkills: (json['matching_skills'] as List)
          .map((s) => s as String)
          .toList(),
      missingSkills: (json['missing_skills'] as List)
          .map((s) => s as String)
          .toList(),
      availabilityOverlap: json['availability_overlap'] as String,
      commitmentAlignment: json['commitment_alignment'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'skill_match': skillMatch,
      'availability_match': availabilityMatch,
      'commitment_match': commitmentMatch,
      'overall_match': overallMatch,
      'matching_skills': matchingSkills,
      'missing_skills': missingSkills,
      'availability_overlap': availabilityOverlap,
      'commitment_alignment': commitmentAlignment,
    };
  }
}
