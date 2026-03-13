import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/ui_helpers.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final destinations = <({String path, IconData icon, String label})>[
      (
        path: '/dashboard',
        icon: Icons.home_rounded,
        label: context.l10n.dashboard,
      ),
      (path: '/tasks', icon: Icons.task_alt_rounded, label: context.l10n.tasks),
      (path: '/farm', icon: Icons.landscape_rounded, label: context.l10n.farm),
      (
        path: '/market',
        icon: Icons.show_chart_rounded,
        label: context.l10n.market,
      ),
    ];
    final index = destinations.indexWhere((item) => item.path == location);
    return Scaffold(
      body: child,
      bottomNavigationBar: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: index < 0 ? 0 : index,
          onDestinationSelected: (selected) =>
              context.go(destinations[selected].path),
          destinations: [
            for (final item in destinations)
              NavigationDestination(icon: Icon(item.icon), label: item.label),
          ],
        ),
      ),
    );
  }
}
