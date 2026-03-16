import 'package:flutter/material.dart';
import '../models/team.dart';
import '../models/user.dart';
import '../core/theme.dart';
import 'skill_chip.dart';
import 'availability_badge.dart';
import 'commitment_badge.dart';
import 'match_progress_bar.dart';

class RecommendationCard extends StatelessWidget {
  final String title;
  final double matchPercentage;
  final List<String> skills;
  final double? availabilityHours;
  final String commitmentLevel;
  final VoidCallback onViewDetails;
  final String? subtitle;

  const RecommendationCard({
    super.key,
    required this.title,
    required this.matchPercentage,
    required this.skills,
    this.availabilityHours,
    required this.commitmentLevel,
    required this.onViewDetails,
    this.subtitle,
  });

  factory RecommendationCard.fromTeam({
    required Team team,
    required VoidCallback onViewDetails,
  }) {
    final openSlots = team.openSlots;
    return RecommendationCard(
      title: team.name,
      subtitle: '$openSlots ${openSlots == 1 ? "slot" : "slots"} available',
      matchPercentage: team.matchPercentage,
      skills: team.roleSlots
          .expand((slot) => slot.requiredSkills.map((s) => s.name))
          .toSet()
          .take(4)
          .toList(),
      commitmentLevel: team.roleSlots.isNotEmpty
          ? team.roleSlots.first.minCommitment
          : 'Medium',
      onViewDetails: onViewDetails,
    );
  }

  factory RecommendationCard.fromUser({
    required User user,
    required VoidCallback onViewDetails,
  }) {
    return RecommendationCard(
      title: user.name,
      subtitle: user.email,
      matchPercentage: 85.0,
      skills: user.skills.map((s) => s.name).take(4).toList(),
      availabilityHours: user.availabilityHours,
      commitmentLevel: user.commitmentLevel,
      onViewDetails: onViewDetails,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            MatchProgressBar(percentage: matchPercentage),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: skills
                  .map((skillName) => Chip(
                        label: Text(skillName),
                        labelStyle: const TextStyle(fontSize: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (availabilityHours != null) ...[
                  AvailabilityBadge(hours: availabilityHours!),
                  const SizedBox(width: 8),
                ],
                CommitmentBadge(level: commitmentLevel),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onViewDetails,
                child: const Text('View Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
