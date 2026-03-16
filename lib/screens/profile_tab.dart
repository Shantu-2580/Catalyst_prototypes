import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/skill_chip.dart';
import '../widgets/availability_badge.dart';
import '../widgets/commitment_badge.dart';
import 'login_screen.dart';
import 'profile_setup_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.currentUser;
    final textTheme = Theme.of(context).textTheme;
    final initials = (auth.userName ?? 'U').isNotEmpty
        ? (auth.userName ?? 'U')[0].toUpperCase()
        : 'U';

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text('Profile',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.15),
              child: Text(initials,
                  style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor)),
            ),
            SizedBox(height: 14),
            Text(auth.userName ?? 'Your Name',
                style: textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            if (auth.userEmail != null)
              Text(auth.userEmail!, style: textTheme.bodyMedium),
            const SizedBox(height: 20),
            Row(
              children: [
                const _StatCard(label: 'Hackathons', value: '3'),
                const SizedBox(width: 10),
                const _StatCard(label: 'Teams', value: '1'),
                const SizedBox(width: 10),
                _StatCard(label: 'Match Rate', value: '91%', accent: AppTheme.successColor),
              ],
            ),
            SizedBox(height: 24),
            if (user != null && user.skills.isNotEmpty) ...[
              const _SectionTitle('My Skills'),
              const SizedBox(height: 10),
              _InfoCard(child: Wrap(
                spacing: 8, runSpacing: 8,
                children: user.skills.map((s) => SkillChip(skill: s, selected: true)).toList(),
              )),
              const SizedBox(height: 20),
            ],
            if (user != null) ...[
              const _SectionTitle('Availability & Commitment'),
              const SizedBox(height: 10),
              _InfoCard(child: Row(children: [
                AvailabilityBadge(hours: user.availabilityHours),
                const SizedBox(width: 12),
                CommitmentBadge(level: user.commitmentLevel),
              ])),
              const SizedBox(height: 20),
            ],
            if (user?.githubUsername != null) ...[
              const _SectionTitle('GitHub'),
              const SizedBox(height: 10),
              _InfoCard(child: Row(children: [
                Icon(Icons.code, color: AppTheme.primaryColor, size: 20),
                SizedBox(width: 10),
                Text(user!.githubUsername!, style: textTheme.bodyLarge),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('Linked',
                      style: TextStyle(fontSize: 12, color: AppTheme.successColor, fontWeight: FontWeight.w600)),
                ),
              ])),
              const SizedBox(height: 20),
            ],
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ProfileSetupScreen(
                      email: auth.userEmail ?? '', name: auth.userName ?? ''),
                )),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit Profile',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
            const SizedBox(height: 24),
            const _SectionTitle('Settings'),
            const SizedBox(height: 10),
            _InfoCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _SettingsRow(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () {}),
                _Divider(),
                _SettingsRow(icon: Icons.lock_outline, label: 'Privacy', onTap: () {}),
                _Divider(),
                _SettingsRow(icon: Icons.manage_accounts_outlined, label: 'Account', onTap: () {}),
                _Divider(),
                _SettingsRow(icon: Icons.help_outline_rounded, label: 'Help & Support', onTap: () {}),
                _Divider(),
                _SettingsRow(
                  icon: Icons.logout_rounded,
                  label: 'Log Out',
                  textColor: Colors.red,
                  iconColor: Colors.red,
                  onTap: () => _confirmLogout(context, auth),
                ),
              ]),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.borderRadius + 4)),
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              auth.logout();
              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false,
              );
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color? accent;

  const _StatCard({required this.label, required this.value, this.accent});

  @override
  Widget build(BuildContext context) {
    final color = accent ?? AppTheme.primaryColor;
    return Expanded(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          side: BorderSide(color: AppTheme.borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          child: Column(children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11),
                textAlign: TextAlign.center),
          ]),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  const _InfoCard({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        side: BorderSide(color: AppTheme.borderColor),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? textColor;
  final Color? iconColor;

  const _SettingsRow({required this.icon, required this.label, required this.onTap, this.textColor, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, size: 20, color: iconColor ?? AppTheme.textSecondary),
          SizedBox(width: 14),
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: textColor ?? AppTheme.textPrimary)),
          ),
          if (textColor == null)
            Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary, size: 20),
        ]),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, indent: 50, color: AppTheme.borderColor);
  }
}
