import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/l10n_ext.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell shell;

  const AppShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) => shell.goBranch(
          index,
          initialLocation: index == shell.currentIndex,
        ),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined), label: l.navHome),
          NavigationDestination(
              icon: const Icon(Icons.alarm_outlined), label: l.navAlarms),
          NavigationDestination(
              icon: const Icon(Icons.self_improvement_outlined),
              label: l.navRoutine),
          NavigationDestination(
              icon: const Icon(Icons.emoji_events_outlined),
              label: l.navRewards),
          NavigationDestination(
              icon: const Icon(Icons.person_outline), label: l.navProfile),
        ],
      ),
    );
  }
}