import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recommendation_provider.dart';
import '../widgets/match_progress_bar.dart';
import '../core/theme.dart';

class MatchExplanationScreen extends StatelessWidget {
  final String id;
  final String title;
  final String type;
  final VoidCallback onJoin;

  const MatchExplanationScreen({
    super.key,
    required this.id,
    required this.title,
    required this.type,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    final explanation = context.read<RecommendationProvider>().getMatchExplanation(id);

    if (explanation == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Match Details')),
        body: const Center(child: Text('No match data available')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Match Details'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    type == 'team' ? 'Team Match Analysis' : 'Member Match Analysis',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Overall Match',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          MatchProgressBar(
                            percentage: explanation.overallMatch,
                            showLabel: false,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${explanation.overallMatch.toInt()}% compatibility',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.code,
                                color: AppTheme.primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Skill Match',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          MatchProgressBar(
                            percentage: explanation.skillMatch,
                            showLabel: false,
                          ),
                          if (explanation.matchingSkills.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              'Matching Skills:',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: explanation.matchingSkills
                                  .map((skill) => Chip(
                                        label: Text(skill),
                                        labelStyle: const TextStyle(fontSize: 12),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.schedule,
                                color: AppTheme.primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Availability Match',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          MatchProgressBar(
                            percentage: explanation.availabilityMatch,
                            showLabel: false,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            explanation.availabilityOverlap,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.flag,
                                color: AppTheme.primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Commitment Match',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          MatchProgressBar(
                            percentage: explanation.commitmentMatch,
                            showLabel: false,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            explanation.commitmentAlignment,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              border: Border(
                top: BorderSide(color: AppTheme.borderColor),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onJoin,
                child: Text(type == 'team' ? 'Join Team' : 'Send Invite'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
