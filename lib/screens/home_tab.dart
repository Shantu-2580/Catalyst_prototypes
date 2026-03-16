import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../providers/recommendation_provider.dart';
import '../providers/team_provider.dart';
import '../widgets/recommendation_card.dart';
import 'match_explanation_screen.dart';
import 'messages_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final recProvider = context.watch<RecommendationProvider>();
    final eventProvider = context.watch<EventProvider>();
    final teamProvider = context.watch<TeamProvider>();
    final textTheme = Theme.of(context).textTheme;
    final firstName = (auth.userName ?? 'there').split(' ').first;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello, $firstName 👋',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            if (eventProvider.selectedEvent != null)
              Text(
                eventProvider.selectedEvent!.name,
                style: textTheme.bodyMedium?.copyWith(fontSize: 12),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MessagesScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: recProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                final event = eventProvider.selectedEvent;
                if (event != null) {
                  recProvider.loadRecommendations(event.id,
                      userId: auth.userId);
                  if (auth.userId != null) {
                    await teamProvider.loadMyTeam(auth.userId!);
                  }
                }
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                children: [
                  // ── Urgency Banner ────────────────────────────────
                  if (eventProvider.selectedEvent != null)
                    _UrgencyBanner(event: eventProvider.selectedEvent!),
                  const SizedBox(height: 24),

                  // ── Recommended Teams ─────────────────────────────
                  _SectionHeader(
                    title: 'Recommended Teams',
                    actionLabel: 'See all',
                    onAction: () {},
                  ),
                  const SizedBox(height: 12),
                  if (recProvider.recommendedTeams.isEmpty)
                    const _EmptyState(
                      icon: Icons.groups_outlined,
                      message: 'No team recommendations yet.\nJoin an event to get started.',
                    )
                  else
                    ...recProvider.recommendedTeams.take(3).map((team) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: RecommendationCard.fromTeam(
                          team: team,
                          onViewDetails: () {
                            Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => MatchExplanationScreen(
                                id: 'team_${team.id}',
                                title: team.name,
                                type: 'team',
                                onJoin: () async {
                                  final userId = auth.userId;
                                  if (userId == null) return;
                                  await context
                                      .read<TeamProvider>()
                                      .joinTeam(team);
                                  if (!context.mounted) return;
                                  Navigator.of(context).pop();
                                },
                              ),
                            ));
                          },
                        ),
                      );
                    }),

                  const SizedBox(height: 24),

                  // ── Recommended Members ───────────────────────────
                  _SectionHeader(
                    title: 'People You Might Team With',
                    actionLabel: 'See all',
                    onAction: () {},
                  ),
                  const SizedBox(height: 12),
                  if (recProvider.recommendedMembers.isEmpty)
                    const _EmptyState(
                      icon: Icons.person_search_outlined,
                      message: 'No member recommendations yet.',
                    )
                  else
                    ...recProvider.recommendedMembers.take(3).map((user) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: RecommendationCard.fromUser(
                          user: user,
                          onViewDetails: () {
                            Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => MatchExplanationScreen(
                                id: 'user_${user.id}',
                                title: user.name,
                                type: 'member',
                                onJoin: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text('Invite sent to ${user.name}')),
                                  );
                                  Navigator.of(context).pop();
                                },
                              ),
                            ));
                          },
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}

// ── Sub-widgets ─────────────────────────────────────────────────────────────

class _UrgencyBanner extends StatelessWidget {
  final dynamic event;
  const _UrgencyBanner({required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryColor.withValues(alpha: 0.75),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.borderRadius + 4),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.event_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Complete your team before slots fill up!',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.white70),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        GestureDetector(
          onTap: onAction,
          child: Text(
            actionLabel,
            style: TextStyle(
              color: AppTheme.primaryColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          Icon(icon, size: 44, color: AppTheme.textSecondary.withValues(alpha: 0.4)),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
