// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/alerty_state.dart';
import '../theme/alerty_theme.dart';
import 'admin_screen.dart';
import 'alerts_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

/// Responsive main shell with live incoming-alert banner and role-aware tabs.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  int? _lastNotifiedAlertId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlertyState>();

    final tabs = <({String label, IconData icon, Widget page})>[
      (label: 'Map & Risk', icon: Icons.map_rounded, page: const HomeScreen()),
      (
        label: 'Alerts',
        icon: Icons.notifications_active_rounded,
        page: const AlertsScreen(),
      ),
      (
        label: 'Settings',
        icon: Icons.tune_rounded,
        page: const SettingsScreen(),
      ),
      if (state.isAdmin)
        (
          label: 'Admin',
          icon: Icons.admin_panel_settings_rounded,
          page: const AdminScreen(),
        ),
    ];

    final currentIndex = _selectedIndex.clamp(0, tabs.length - 1);

    final bannerAlert = state.liveBannerAlert;
    if (bannerAlert != null && bannerAlert.id != _lastNotifiedAlertId) {
      _lastNotifiedAlertId = bannerAlert.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AlertyTheme.riskSevere,
            behavior: SnackBarBehavior.floating,
            content: Text(
              'LIVE ALERT: ${bannerAlert.title}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            action: SnackBarAction(
              label: 'VIEW',
              textColor: Colors.white,
              onPressed: () {
                setState(() => _selectedIndex = 1);
                state.dismissLiveBanner();
              },
            ),
          ),
        );
      });
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 800;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AlertyTheme.surface,
            titleSpacing: 16,
            title: Row(
              children: [
                const Icon(
                  Icons.sensors_rounded,
                  color: AlertyTheme.riskHigh,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Text(
                  'ALERTY',
                  style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(width: 12),
                if (state.isAdmin)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AlertyTheme.riskHigh.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'ADMIN',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AlertyTheme.riskHigh,
                      ),
                    ),
                  ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 9,
                      color: state.isStreamConnected
                          ? AlertyTheme.riskLow
                          : AlertyTheme.riskModerate,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      state.isStreamConnected ? 'Live' : 'Connecting',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AlertyTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              if (bannerAlert != null)
                Material(
                  color: AlertyTheme.riskSevere.withValues(alpha: 0.92),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${bannerAlert.title} — ${bannerAlert.message}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() => _selectedIndex = 1);
                            state.dismissLiveBanner();
                          },
                          child: const Text(
                            'OPEN',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        IconButton(
                          onPressed: state.dismissLiveBanner,
                          icon: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: Row(
                  children: [
                    if (isWide)
                      NavigationRail(
                        backgroundColor: AlertyTheme.surface,
                        selectedIndex: currentIndex,
                        labelType: NavigationRailLabelType.all,
                        onDestinationSelected: (i) =>
                            setState(() => _selectedIndex = i),
                        destinations: [
                          for (final tab in tabs)
                            NavigationRailDestination(
                              icon:
                                  tab.label == 'Alerts' && state.unreadCount > 0
                                  ? Badge.count(
                                      count: state.unreadCount,
                                      child: Icon(tab.icon),
                                    )
                                  : Icon(tab.icon),
                              label: Text(tab.label),
                            ),
                        ],
                      ),
                    Expanded(child: tabs[currentIndex].page),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  backgroundColor: AlertyTheme.surface,
                  selectedIndex: currentIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedIndex = i),
                  destinations: [
                    for (final tab in tabs)
                      NavigationDestination(
                        icon: tab.label == 'Alerts' && state.unreadCount > 0
                            ? Badge.count(
                                count: state.unreadCount,
                                child: Icon(tab.icon),
                              )
                            : Icon(tab.icon),
                        label: tab.label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}
