import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/team_provider.dart';
import '../providers/event_provider.dart';
import '../providers/auth_provider.dart';
import '../services/mock_data_service.dart';
import '../models/skill.dart';
import '../widgets/skill_chip.dart';
import '../widgets/role_slot_card.dart';
import '../core/theme.dart';

class CreateTeamScreen extends StatefulWidget {
  const CreateTeamScreen({super.key});

  @override
  State<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends State<CreateTeamScreen> {
  final _teamNameController = TextEditingController();
  final _roleTitleController = TextEditingController();
  final List<Skill> _selectedSkills = [];
  String _selectedCommitment = 'Medium';
  final List<String> _commitmentLevels = ['Low', 'Medium', 'High'];
  final _availableSkills = MockDataService.getAvailableSkills();
  bool _isCreating = false;

  @override
  void dispose() {
    _teamNameController.dispose();
    _roleTitleController.dispose();
    super.dispose();
  }

  void _addRoleSlot() {
    if (_roleTitleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a role title')),
      );
      return;
    }

    if (_selectedSkills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one skill')),
      );
      return;
    }

    context.read<TeamProvider>().addRoleSlot(
          _roleTitleController.text,
          List.from(_selectedSkills),
          _selectedCommitment,
        );

    setState(() {
      _roleTitleController.clear();
      _selectedSkills.clear();
      _selectedCommitment = 'Medium';
    });
  }

  Future<void> _createTeam() async {
    final teamProvider = context.read<TeamProvider>();
    
    if (teamProvider.teamName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a team name')),
      );
      return;
    }

    if (teamProvider.createTeamSlots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one role slot')),
      );
      return;
    }

    setState(() => _isCreating = true);

    try {
      final eventId = context.read<EventProvider>().selectedEvent!.id;
      final leaderId = context.read<AuthProvider>().userId!;
      
      await teamProvider.createTeam(eventId, leaderId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Team created successfully!')),
        );
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isCreating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  border: Border(
                    bottom: BorderSide(color: AppTheme.borderColor),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Create Team',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Team Name',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Consumer<TeamProvider>(
                        builder: (context, teamProvider, _) {
                          return TextField(
                            controller: _teamNameController,
                            decoration: const InputDecoration(
                              hintText: 'Enter team name',
                              prefixIcon: Icon(Icons.group),
                            ),
                            onChanged: (value) => teamProvider.setTeamName(value),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Role Slots',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Consumer<TeamProvider>(
                        builder: (context, teamProvider, _) {
                          if (teamProvider.createTeamSlots.isEmpty) {
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Center(
                                  child: Text(
                                    'No role slots added yet',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                              ),
                            );
                          }

                          return Column(
                            children: teamProvider.createTeamSlots
                                .map((slot) => Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: RoleSlotCard(
                                        slot: slot,
                                        onRemove: () => teamProvider.removeRoleSlot(slot.id),
                                      ),
                                    ))
                                .toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add Role Slot',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _roleTitleController,
                                decoration: const InputDecoration(
                                  labelText: 'Role Title',
                                  hintText: 'e.g., Frontend Developer',
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Required Skills',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _availableSkills.map((skill) {
                                  final isSelected = _selectedSkills.contains(skill);
                                  return SkillChip(
                                    skill: skill,
                                    selected: isSelected,
                                    onTap: () {
                                      setState(() {
                                        if (isSelected) {
                                          _selectedSkills.remove(skill);
                                        } else {
                                          _selectedSkills.add(skill);
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                value: _selectedCommitment,
                                decoration: const InputDecoration(
                                  labelText: 'Minimum Commitment',
                                ),
                                items: _commitmentLevels.map((level) {
                                  return DropdownMenuItem(
                                    value: level,
                                    child: Text(level),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _selectedCommitment = value);
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _addRoleSlot,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add Role'),
                                ),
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
                    onPressed: _isCreating ? null : _createTeam,
                    child: _isCreating
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Create Team'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
