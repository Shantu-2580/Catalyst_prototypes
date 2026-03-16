import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recommendation_provider.dart';
import '../providers/team_provider.dart';
import '../widgets/recommendation_card.dart';
import '../core/theme.dart';
import 'match_explanation_screen.dart';
import 'my_team_screen.dart';
import 'create_team_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showCreateTeamSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreateTeamScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Recommended Teams'),
            Tab(text: 'Recommended Members'),
            Tab(text: 'My Team'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRecommendedTeamsTab(),
          _buildRecommendedMembersTab(),
          const MyTeamScreen(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateTeamSheet,
        icon: const Icon(Icons.add),
        label: const Text('Create Team'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildRecommendedTeamsTab() {
    return Consumer<RecommendationProvider>(
      builder: (context, recProvider, _) {
        if (recProvider.recommendedTeams.isEmpty) {
          return const Center(
            child: Text('No team recommendations available'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: recProvider.recommendedTeams.length,
          itemBuilder: (context, index) {
            final team = recProvider.recommendedTeams[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RecommendationCard.fromTeam(
                team: team,
                onViewDetails: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MatchExplanationScreen(
                        id: 'team_${team.id}',
                        title: team.name,
                        type: 'team',
                        onJoin: () {
                          context.read<TeamProvider>().joinTeam(team);
                          Navigator.of(context).pop();
                          _tabController.animateTo(2);
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRecommendedMembersTab() {
    return Consumer<RecommendationProvider>(
      builder: (context, recProvider, _) {
        if (recProvider.recommendedMembers.isEmpty) {
          return const Center(
            child: Text('No member recommendations available'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: recProvider.recommendedMembers.length,
          itemBuilder: (context, index) {
            final user = recProvider.recommendedMembers[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RecommendationCard.fromUser(
                user: user,
                onViewDetails: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MatchExplanationScreen(
                        id: 'user_${user.id}',
                        title: user.name,
                        type: 'member',
                        onJoin: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Invite sent to ${user.name}')),
                          );
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
