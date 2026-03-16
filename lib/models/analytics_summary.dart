class AnalyticsSummary {
  final int totalUsers;
  final int totalTeams;
  final double averageMatchScore;
  final int femaleUsers;
  final int maleUsers;

  const AnalyticsSummary({
    required this.totalUsers,
    required this.totalTeams,
    required this.averageMatchScore,
    required this.femaleUsers,
    required this.maleUsers,
  });

  factory AnalyticsSummary.fromJson(Map<String, dynamic> json) {
    return AnalyticsSummary(
      totalUsers: json['total_users'] as int,
      totalTeams: json['total_teams'] as int,
      averageMatchScore: (json['average_match_score'] as num).toDouble(),
      femaleUsers: json['female_users'] as int,
      maleUsers: json['male_users'] as int,
    );
  }

  double get femaleRatio {
    final total = femaleUsers + maleUsers;
    if (total == 0) {
      return 0;
    }
    return femaleUsers / total;
  }
}
