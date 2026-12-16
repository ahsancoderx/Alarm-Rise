import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../data/database/database_provider.dart';
import '../../../data/models/fitness_exercise.dart';
import '../../alarms/widgets/workout_picker.dart';
import '../../premium/premium_providers.dart';
import '../../premium/premium_screen.dart';
import '../../premium/premium_widgets.dart';
import '../../rewards/providers/rewards_providers.dart';
import 'quick_workout_screen.dart';

class FitnessTab extends ConsumerStatefulWidget {
  const FitnessTab({super.key});

  @override
  ConsumerState<FitnessTab> createState() => _FitnessTabState();
}

class _FitnessTabState extends ConsumerState<FitnessTab> {
  FitnessExercise _exercise = FitnessExercise.squats;
  int _reps = FitnessExercise.squats.defaultReps;

  Future<void> _start(bool premium, int freeLeft) async {
    // Premium nahi hai aur free uses khatam -> paywall
    if (!premium && freeLeft <= 0) {
      openPremium(context);
      return;
    }

    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => QuickWorkoutScreen(exercise: _exercise, reps: _reps),
      ),
    );

    // Sirf free user ka count barhao, aur sirf complete workout par
    if (completed == true && !premium) {
      final db = ref.read(databaseProvider);
      final used =
          int.tryParse((await db.getSettings())['free_workouts_used'] ?? '0') ??
              0;
      await db.setSetting('free_workouts_used', '${used + 1}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final stats = ref.watch(statsProvider);
    final premium = ref.watch(isPremiumProvider);
    final freeLeft = ref.watch(freeWorkoutsLeftProvider);
    final locked = !premium && freeLeft <= 0;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.fitness_center_rounded,
                    color: AppColors.orange, size: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.workoutsCompleted(stats.workouts),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(
                        l.workoutXpNote,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(l.quickWorkout,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            if (locked) ...[
              const SizedBox(width: 8),
              const PremiumBadge(),
            ],
          ],
        ),
        if (!premium) ...[
          const SizedBox(height: 4),
          Text(
            freeLeft > 0
                ? l.freeWorkoutsLeft(freeLeft, freeWorkoutLimit)
                : l.freeWorkoutsUsedUp,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: freeLeft > 0 ? AppColors.textSecondary : AppColors.orange,
            ),
          ),
        ],
        const SizedBox(height: 10),
        WorkoutPicker(
          exercise: _exercise,
          reps: _reps,
          onExercise: (e) => setState(() {
            _exercise = e;
            _reps = e.defaultReps;
          }),
          onReps: (r) => setState(() => _reps = r),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 56,
          child: FilledButton.icon(
            onPressed: () => _start(premium, freeLeft),
            icon: Icon(locked ? Icons.lock_rounded : Icons.play_arrow_rounded),
            label: Text(
              locked
                  ? l.unlockQuickWorkout
                  : l.startExercise(localizedExerciseTitle(l, _exercise)),
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}