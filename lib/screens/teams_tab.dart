import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'package:provider/provider.dart';

import '../providers/team_provider.dart';
import '../screens/create_team_screen.dart';
import 'messages_screen.dart';

class TeamsTab extends StatefulWidget {
  const TeamsTab({super.key});

  @override
  State<TeamsTab> createState() => _TeamsTabState();
}

class _TeamsTabState extends State<TeamsTab> {
  bool _showActive = true;

  @override
  Widget build(BuildContext context) {
    final teamProvider = context.watch<TeamProvider>();
    final textTheme = Theme.of(context).textTheme;
    final myTeam = teamProvider.myTeam;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text('My Teams',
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const CreateTeamScreen(),
          );
        },
        backgroundColor: AppTheme.primaryColor,
        child: Icon(Icons.add, color: Colors.white),
      ),
      body: teamProvider.isLoadingTeam
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              children: [
                // ── Active / Past toggle ──────────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.borderColor.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      _ToggleTab(
                        label: 'Active Teams',
                        active: _showActive,
                        onTap: () => setState(() => _showActive = true),
                      ),
                      _ToggleTab(
                        label: 'Past Teams',
                        active: !_showActive,
                        onTap: () => setState(() => _showActive = false),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Team Cards ────────────────────────────────────
                if (myTeam != null && _showActive) ...[
                  _TeamCard(
                    teamName: myTeam.name,
                    eventName: 'Active Event',
                    yourRole: 'Member',
                    memberCount: myTeam.members.length,
                    totalSlots: myTeam.members.length + myTeam.openSlots,
                    openRoles: myTeam.roleSlots
                        .where((s) => !s.filled)
                        .map((s) => s.title)
                        .toList(),
                    requestCount: teamProvider.joinRequests.length,
                    onManage: () {},
                    onChat: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const MessagesScreen()),
                    ),
                    onLeave: () => _confirmLeave(context, teamProvider),
                  ),
                ] else if (_showActive)
                  _EmptyTeams(
                    onCreateTeam: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const CreateTeamScreen(),
                      );
                    },
                  ),

                if (!_showActive)
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Icon(Icons.history_outlined,
                            size: 48,
                            color: AppTheme.textSecondary
                                .withValues(alpha: 0.4)),
                        const SizedBox(height: 12),
                        Text('No past teams',
                            style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  void _confirmLeave(BuildContext context, TeamProvider teamProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadius + 4),
        ),
        title: const Text('Leave Team'),
        content: const Text('Are you sure you want to leave this team?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              teamProvider.clearTeam();
              Navigator.pop(ctx);
            },
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

class _TeamCard extends StatelessWidget {
  final String teamName;
  final String eventName;
  final String yourRole;
  final int memberCount;
  final int totalSlots;
  final List<String> openRoles;
  final int requestCount;
  final VoidCallback onManage;
  final VoidCallback onChat;
  final VoidCallback onLeave;

  const _TeamCard({
    required this.teamName,
    required this.eventName,
    required this.yourRole,
    required this.memberCount,
    required this.totalSlots,
    required this.openRoles,
    required this.requestCount,
    required this.onManage,
    required this.onChat,
    required this.onLeave,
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
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(teamName,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(eventName,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
                if (requestCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.warningColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Requests ($requestCount)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.warningColor,
                      ),
                    ),
                  ),
                IconButton(
                  icon: Icon(Icons.exit_to_app,
                      color: Colors.red, size: 20),
                  onPressed: onLeave,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Role badges
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _RoleBadge(label: 'You: $yourRole', filled: true),
                ...openRoles.map((r) =>
                    _RoleBadge(label: 'Open: $r', filled: false)),
              ],
            ),
            const SizedBox(height: 12),

            // Member avatars + count
            Row(
              children: [
                SizedBox(
                  height: 32,
                  width: (memberCount.clamp(1, 4) * 22 + 10).toDouble(),
                  child: Stack(
                    children: List.generate(
                      memberCount.clamp(1, 4),
                      (i) => Positioned(
                        left: i * 22.0,
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: AppTheme.primaryColor
                              .withValues(alpha: 0.15 + i * 0.1),
                          child: Text(
                            String.fromCharCode(65 + i),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$memberCount / $totalSlots members',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onManage,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Manage Team',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onChat,
                    icon: const Icon(Icons.chat_bubble_outline, size: 16),
                    label: const Text('Chat',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String label;
  final bool filled;

  const _RoleBadge({required this.label, required this.filled});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: filled
            ? AppTheme.primaryColor
            : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: filled ? AppTheme.primaryColor : AppTheme.secondaryColor,
          style: filled ? BorderStyle.solid : BorderStyle.solid,
          width: filled ? 0 : 1.5,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: filled ? Colors.white : AppTheme.secondaryColor,
        ),
      ),
    );
  }
}

class _ToggleTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ToggleTab(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: active ? AppTheme.primaryColor : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyTeams extends StatelessWidget {
  final VoidCallback onCreateTeam;
  const _EmptyTeams({required this.onCreateTeam});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius + 4),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          Icon(Icons.group_add_outlined,
              size: 52,
              color: AppTheme.textSecondary.withValues(alpha: 0.4)),
          SizedBox(height: 14),
          Text(
            'You\'re not in a team yet',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            'Join a recommended team or create your own',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: onCreateTeam,
            icon: const Icon(Icons.add),
            label: const Text('Create Team'),
          ),
        ],
      ),
    );
  }
}
