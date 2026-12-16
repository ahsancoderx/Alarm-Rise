import 'package:flutter/material.dart';
import '../../../core/utils/l10n_ext.dart';
import 'fitness_tab.dart';
import 'habits_tab.dart';
import 'namaz_tab.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.navRoutine),
          bottom: TabBar(
            tabs: [
              Tab(text: l.tabHabits),
              Tab(text: l.tabFitness),
              Tab(text: l.tabNamaz),
            ],
          ),
        ),
        body: const TabBarView(
          children: [HabitsTab(), FitnessTab(), NamazTab()],
        ),
      ),
    );
  }
}