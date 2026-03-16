import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../services/mock_data_service.dart';
import '../widgets/skill_chip.dart';
import '../core/theme.dart';
import 'event_selection_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final String email;
  final String name;

  const ProfileSetupScreen({
    super.key,
    required this.email,
    required this.name,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _githubController = TextEditingController();
  final _availableSkills = MockDataService.getAvailableSkills();
  final List<String> _commitmentLevels = ['Low', 'Medium', 'High'];
  bool _isLoading = false;

  @override
  void dispose() {
    _githubController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    final userProvider = context.read<UserProvider>();
    
    if (userProvider.selectedSkills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one skill')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      userProvider.setGithubUsername(
        _githubController.text.isEmpty ? null : _githubController.text,
      );
      
      await userProvider.saveProfile(
        authProvider.userId!,
        widget.email,
        widget.name,
      );

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const EventSelectionScreen()),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Setup'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Your Skills',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose skills you are proficient in',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Consumer<UserProvider>(
                      builder: (context, userProvider, _) {
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _availableSkills.map((skill) {
                            final isSelected = userProvider.selectedSkills.contains(skill);
                            return SkillChip(
                              skill: skill,
                              selected: isSelected,
                              onTap: () => userProvider.toggleSkill(skill),
                            );
                          }).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Availability',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hours you can dedicate per day',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Consumer<UserProvider>(
                      builder: (context, userProvider, _) {
                        return Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Hours per day:',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                Text(
                                  '${userProvider.availabilityHours.toInt()}h',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                            Slider(
                              value: userProvider.availabilityHours,
                              min: 1,
                              max: 12,
                              divisions: 11,
                              label: '${userProvider.availabilityHours.toInt()}h',
                              onChanged: (value) => userProvider.setAvailability(value),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Commitment Level',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Consumer<UserProvider>(
                      builder: (context, userProvider, _) {
                        return DropdownButtonFormField<String>(
                          value: userProvider.commitmentLevel,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.flag),
                          ),
                          items: _commitmentLevels.map((level) {
                            return DropdownMenuItem(
                              value: level,
                              child: Text(level),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              userProvider.setCommitment(value);
                            }
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'GitHub Username (Optional)',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _githubController,
                      decoration: const InputDecoration(
                        hintText: 'Enter your GitHub username',
                        prefixIcon: Icon(Icons.code),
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
                  onPressed: _isLoading ? null : _handleContinue,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Continue'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
