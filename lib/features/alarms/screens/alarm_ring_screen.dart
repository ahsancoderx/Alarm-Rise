import 'package:alarm/alarm.dart' as plugin;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/alarm_scheduler.dart';
import '../../../core/services/audio_control.dart';
import '../../../core/services/photo_service.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../data/database/database_provider.dart';
import '../../../data/models/alarm.dart';
import '../../../data/models/alarm_category.dart';
import '../../missions/face/face_mission.dart';
import '../../missions/fitness/workout_mission.dart';
import '../../missions/hunt/hunt_mission.dart';
import '../../missions/math_mission.dart';
import '../../missions/photo_mission.dart';
import '../providers/alarms_provider.dart';
import '../../prayer/models/prayer.dart';
import '../../prayer/models/prayer_config.dart';
import '../../prayer/providers/prayer_providers.dart';
import '../../rewards/providers/rewards_providers.dart';
import '../../rewards/services/rewards_service.dart';
import '../../../core/utils/motivation_bank.dart';
import '../../missions/typing/typing_mission.dart';
import '../../missions/shake/shake_mission.dart';
import '../widgets/azan_dismiss.dart';

class AlarmRingScreen extends ConsumerStatefulWidget {
  final int alarmId;
  const AlarmRingScreen({super.key, required this.alarmId});

  @override
  ConsumerState<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends ConsumerState<AlarmRingScreen> {
  Alarm? _alarm;
  Prayer? _prayer; // null = namaz alarm nahi
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    _load();
    AudioControl.listenVolumeKeys(_silenceByKey);
  }

  @override
  void dispose() {
    AudioControl.listenVolumeKeys(null);
    super.dispose();
  }

  Future<void> _load() async {
    final db = ref.read(databaseProvider);
    final row = await db.getAlarm(widget.alarmId);
    if (!mounted) return;
    if (row == null) {
      await plugin.Alarm.stop(widget.alarmId);
      appRouter.go('/home');
      return;
    }
    // Settings seedha DB se: alarm se cold start ho to provider ready nahi hota.
    final cfg = PrayerConfig(await db.getSettings());
    _prayer = Prayer.values
        .where((p) => cfg.alarm(p).alarmId == widget.alarmId)
        .firstOrNull;
    if (!mounted) return;
    setState(() => _alarm = alarmFromRow(row));
  }

  Future<void> _toggleMute() async {
    final next = !_muted;
    final ok = await AudioControl.setAlarmVolume(next ? 0.0 : 1.0);
    if (ok && mounted) setState(() => _muted = next);
  }

  /// Volume button dabane par sound band (vibration chalti rahegi).
  Future<void> _silenceByKey() async {
    final a = _alarm;
    // Vibration off ho to alarm chup nahi hona chahiye
    if (a == null || _muted || !a.vibrate) return;
    final ok = await AudioControl.setAlarmVolume(0.0);
    if (!ok || !mounted) return;
    setState(() => _muted = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.soundOffFinish)));
  }

  /// reward=false: namaz alarm (namaz ka XP tick se milta hai).
  Future<void> _complete({bool reward = true}) async {
    final a = _alarm!;
    await plugin.Alarm.stop(a.id); // package purani volume khud wapas kar deta hai

    // Namaz alarm ho to agle din ka waqt lagao, warna purana tareeqa.
    var handled = false;
    try {
      handled = await ref.read(prayerServiceProvider).refreshAlarm(a.id);
    } catch (_) {}
    if (!handled) {
      if (a.days.isEmpty) {
        await ref.read(databaseProvider).setEnabled(a.id, false);
      } else {
        await AlarmScheduler.schedule(a);
      }
    }

    if (!reward) {
      appRouter.go('/home');
      return;
    }

    AwardResult? award;
    try {
      award = await ref.read(rewardsServiceProvider).awardAlarm(a);
    } catch (_) {
      // XP ka masla alarm band hone se na rokay
    }
    appRouter.go('/done', extra: award);
  }

  /// Camera wale missions mein header chhota rakhte hain.
  bool _isCompact(Alarm a) =>
      a.category == AlarmCategory.fitness ||
      a.category == AlarmCategory.face ||
      a.category == AlarmCategory.sky ||
      a.category == AlarmCategory.room ||
      a.category == AlarmCategory.hunt ||
      a.category == AlarmCategory.typing ||
      a.category == AlarmCategory.shake;

  Widget _buildMission(Alarm a) {
    final l = context.l10n;

    // Namaz alarm + koi mission nahi = azan screen
    if (_prayer != null && a.category == AlarmCategory.simple) {
      return AzanDismiss(
        title: _prayer!.title,
        tone: a.tone,
        onDone: () => _complete(reward: false),
      );
    }

    switch (a.category) {
      case AlarmCategory.math:
        return MathMission(onSolved: _complete);
      case AlarmCategory.sky:
        return PhotoMission(
          icon: Icons.wb_sunny_rounded,
          instruction: l.skyInstruction,
          verify: PhotoService.verifySky,
          onSolved: _complete,
        );
      case AlarmCategory.room:
        return PhotoMission(
          icon: Icons.meeting_room_rounded,
          instruction: l.roomInstruction,
          referencePath: a.referencePhoto,
          verify: (path) => PhotoService.verifyRoom(a.referenceLabels, path),
          onSolved: _complete,
        );
      case AlarmCategory.fitness:
        return WorkoutMission(
          exercise: a.workout,
          reps: a.reps,
          onSolved: _complete,
        );
      case AlarmCategory.face:
        return FaceMission(onSolved: _complete);
      case AlarmCategory.hunt:
        return HuntMission(
          itemIds: a.huntItemId,
          onSolved: _complete,
        );
      case AlarmCategory.typing:
        return TypingMission(
          hour: a.hour,
          lines: typingLines(a.reps),
          onSolved: _complete,
        );
      case AlarmCategory.shake:
        return ShakeMission(swings: a.reps, onSolved: _complete);
      default:
        return _SimpleDismiss(onDismiss: _complete);
    }
  }

  Widget _header(Alarm a) {
    final l = context.l10n;
    final compact = _isCompact(a);

    final muteButton = a.vibrate
        ? (compact
            ? IconButton(
                onPressed: _toggleMute,
                tooltip: _muted ? l.unmuteSound : l.muteSound,
                icon: Icon(_muted
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded),
              )
            : TextButton.icon(
                onPressed: _toggleMute,
                icon: Icon(_muted
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded),
                label:
                    Text(_muted ? l.unmuteSound : l.muteSoundVibration),
              ))
        : null;

    if (compact) {
      return Row(
        children: [
          Icon(a.category.icon, size: 28, color: a.category.color),
          const SizedBox(width: 10),
          Text(a.timeText,
              style:
                  const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
          const SizedBox(width: 4),
          Text(a.period,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.orange)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              a.label.isNotEmpty ? a.label : a.missionText,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ?muteButton,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Icon(a.category.icon, size: 48, color: a.category.color),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(a.timeText,
                style: const TextStyle(
                    fontSize: 64, fontWeight: FontWeight.w800, height: 1)),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(a.period,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.orange)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          a.label.isNotEmpty ? a.label : a.missionText,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, color: AppColors.textSecondary),
        ),
        if (muteButton != null)
          Padding(padding: const EdgeInsets.only(top: 8), child: muteButton),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = _alarm;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: a == null
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(a),
                      if (_isCompact(a)) const SizedBox(height: 8),
                      Expanded(
                        // Hunt ka apna layout hai (camera Expanded hai),
                        // is liye usay scroll view mein nahi daalte.
                        child: a.category == AlarmCategory.hunt
                            ? _buildMission(a)
                            : SingleChildScrollView(child: _buildMission(a)),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _SimpleDismiss extends StatelessWidget {
  final VoidCallback onDismiss;
  const _SimpleDismiss({required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        const SizedBox(height: 40),
        Text(l.goodMorningRise,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity,
          height: 72,
          child: FilledButton(
            onPressed: onDismiss,
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
            child: Text(l.dismiss,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }
}