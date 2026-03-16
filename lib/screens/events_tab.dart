import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../models/event.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../providers/recommendation_provider.dart';
import '../providers/team_provider.dart';
import 'messages_screen.dart';

class EventsTab extends StatefulWidget {
  const EventsTab({super.key});

  @override
  State<EventsTab> createState() => _EventsTabState();
}

class _EventsTabState extends State<EventsTab> {
  String _filter = 'All';
  final List<String> _filters = ['All', 'Open', 'Upcoming', 'My Events'];

  String _formatDateRange(Event event) {
    final fmt = DateFormat('MMM d');
    return '${fmt.format(event.startDate)} – ${fmt.format(event.endDate)}, ${event.startDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();
    final textTheme = Theme.of(context).textTheme;

    final events = eventProvider.events;
    final featured = events.isNotEmpty ? events.first : null;
    final moreEvents = events.length > 1 ? events.sublist(1) : <Event>[];

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text('Events',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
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
      body: eventProvider.isLoading && events.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              children: [
                // ── Filter chips ─────────────────────────────────────
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final f = _filters[i];
                      final active = _filter == f;
                      return GestureDetector(
                        onTap: () => setState(() => _filter = f),
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: active
                                ? AppTheme.primaryColor
                                : AppTheme.cardColor,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: active
                                  ? AppTheme.primaryColor
                                  : AppTheme.borderColor,
                            ),
                          ),
                          child: Text(
                            f,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: active
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // ── Featured Event ────────────────────────────────────
                if (featured != null) ...[
                  Text('Featured Event',
                      style: textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  _FeaturedEventCard(
                    event: featured,
                    dateRange: _formatDateRange(featured),
                    onJoin: () async {
                      eventProvider.selectEvent(featured);
                      final userId = context.read<AuthProvider>().userId;
                      context
                          .read<RecommendationProvider>()
                          .loadRecommendations(featured.id, userId: userId);
                      if (userId != null) {
                        await context
                            .read<TeamProvider>()
                            .loadMyTeam(userId);
                      }
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text('Now viewing ${featured.name}')),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],

                // ── More Events ───────────────────────────────────────
                if (moreEvents.isNotEmpty) ...[
                  Text('More Events',
                      style: textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  ...moreEvents.map((event) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _EventListCard(
                          event: event,
                          dateRange: _formatDateRange(event),
                          onTap: () async {
                            eventProvider.selectEvent(event);
                            final userId =
                                context.read<AuthProvider>().userId;
                            context
                                .read<RecommendationProvider>()
                                .loadRecommendations(event.id,
                                    userId: userId);
                            if (userId != null) {
                              await context
                                  .read<TeamProvider>()
                                  .loadMyTeam(userId);
                            }
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content:
                                      Text('Now viewing ${event.name}')),
                            );
                          },
                        ),
                      )),
                ],

                if (events.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: Text('No events available')),
                  ),
              ],
            ),
    );
  }
}

// ── Cards ────────────────────────────────────────────────────────────────────

class _FeaturedEventCard extends StatelessWidget {
  final Event event;
  final String dateRange;
  final VoidCallback onJoin;

  const _FeaturedEventCard({
    required this.event,
    required this.dateRange,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius + 4),
        side: BorderSide(color: AppTheme.borderColor),
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.event_rounded,
                      color: AppTheme.primaryColor, size: 20),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(dateRange,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Location
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 14, color: AppTheme.textSecondary),
                SizedBox(width: 4),
                Text(event.location,
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
            const SizedBox(height: 12),
            // Tags
            Wrap(
              spacing: 8,
              children: [
                _Tag(label: '48hr Hackathon', color: AppTheme.secondaryColor),
                _Tag(label: 'Open Registration', color: AppTheme.secondaryColor),
              ],
            ),
            SizedBox(height: 16),
            // Description
            Text(event.description,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            // Join Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onJoin,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  ),
                ),
                child: const Text('Join Event',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventListCard extends StatelessWidget {
  final Event event;
  final String dateRange;
  final VoidCallback onTap;

  const _EventListCard({
    required this.event,
    required this.dateRange,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        side: BorderSide(color: AppTheme.borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text(dateRange,
                        style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 6),
                    _Tag(
                        label: 'Open Slots',
                        color: AppTheme.secondaryColor),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
