import 'package:flutter/material.dart';
import 'fitness_tab.dart';
import 'habits_tab.dart';
import 'namaz_tab.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Routine'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Habits'),
              Tab(text: 'Fitness'),
              Tab(text: 'Namaz'),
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