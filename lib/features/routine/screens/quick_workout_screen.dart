import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../data/models/fitness_exercise.dart';
import '../../missions/fitness/workout_mission.dart';
import '../../rewards/providers/rewards_providers.dart';

class QuickWorkoutScreen extends ConsumerStatefulWidget {
  final FitnessExercise exercise;
  final int reps;
  const QuickWorkoutScreen(
      {super.key, required this.exercise, required this.reps});

  @override
  ConsumerState<QuickWorkoutScreen> createState() =>
      _QuickWorkoutScreenState();
}

class _QuickWorkoutScreenState extends ConsumerState<QuickWorkoutScreen> {
  bool _done = false;

  Future<void> _onSolved() async {
    if (_done) return;
    _done = true;
    final r = await ref
        .read(rewardsServiceProvider)
        .awardWorkout(widget.exercise, widget.reps);
    if (!mounted) return;
    final l = context.l10n;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(l.workoutComplete),
        content: Text(r.xp > 0
            ? l.xpCoins(r.xp, r.coins)
            : l.workoutLimitReached),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.done),
          ),
        ],
      ),
    );
    // true = workout complete, FitnessTab free-use count barhaye ga
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(localizedExerciseTitle(context.l10n, widget.exercise))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: WorkoutMission(
            exercise: widget.exercise,
            reps: widget.reps,
            onSolved: _onSolved,
          ),
        ),
      ),
    );
  }
}