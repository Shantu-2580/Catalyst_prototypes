import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../providers/recommendation_provider.dart';
import '../providers/team_provider.dart';
import 'home_tab.dart';
import 'events_tab.dart';
import 'teams_tab.dart';
import 'profile_tab.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const List<_NavItem> _navItems = [
    _NavItem(label: 'Home', icon: Icons.home_outlined, activeIcon: Icons.home),
    _NavItem(
        label: 'Events',
        icon: Icons.event_outlined,
        activeIcon: Icons.event),
    _NavItem(
        label: 'Teams',
        icon: Icons.group_outlined,
        activeIcon: Icons.group),
    _NavItem(
        label: 'Profile',
        icon: Icons.person_outline,
        activeIcon: Icons.person),
  ];

  final List<Widget> _tabs = const [
    HomeTab(),
    EventsTab(),
    TeamsTab(),
    ProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final eventProvider = context.read<EventProvider>();
    if (eventProvider.events.isEmpty) {
      eventProvider.loadEvents();
    }
    final selectedEvent = eventProvider.selectedEvent ??
        (eventProvider.events.isNotEmpty ? eventProvider.events.first : null);
    if (selectedEvent != null) {
      if (eventProvider.selectedEvent == null) {
        eventProvider.selectEvent(selectedEvent);
      }
      final userId = context.read<AuthProvider>().userId;
      context
          .read<RecommendationProvider>()
          .loadRecommendations(selectedEvent.id, userId: userId);
      if (userId != null) {
        await context.read<TeamProvider>().loadMyTeam(userId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      // ── Chat / Notification overlay buttons injected via AppBar in each tab ──
      // We pass the chat callback via a shared app-level mechanism.
      // See individual tabs for their own AppBars.
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          border: Border(
            top: BorderSide(color: AppTheme.borderColor, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: List.generate(_navItems.length, (index) {
                final item = _navItems[index];
                final isActive = _currentIndex == index;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _currentIndex = index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: Duration(milliseconds: 200),
                          child: Icon(
                            isActive ? item.activeIcon : item.icon,
                            key: ValueKey(isActive),
                            color: isActive
                                ? AppTheme.primaryColor
                                : AppTheme.textSecondary,
                            size: 24,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: isActive
                                ? AppTheme.primaryColor
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
