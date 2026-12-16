import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../core/utils/rewards_logic.dart';
import '../../alarms/providers/alarms_provider.dart';
import '../../home/providers/clock_provider.dart';
import '../../prayer/models/prayer.dart';
import '../../prayer/models/prayer_l10n.dart';
import '../../prayer/providers/prayer_providers.dart';
import '../../rewards/providers/rewards_providers.dart';
import 'namaz_sheets.dart';

class NamazTab extends ConsumerWidget {
  const NamazTab({super.key});

  Future<void> _toggle(BuildContext context, WidgetRef ref, Prayer p,
      DateTime time, DateTime now, bool isDone, String today) async {
    final l = context.l10n;
    final m = ScaffoldMessenger.of(context);
    if (!isDone && now.isBefore(time)) {
      m.clearSnackBars();
      m.showSnackBar(SnackBar(
          duration: const Duration(seconds: 1),
          content: Text(l.prayerNotStarted(prayerName(l, p)))));
      return;
    }
    await ref.read(rewardsServiceProvider).togglePrayer(p, today, !isDone);
    if (!context.mounted) return;
    m.clearSnackBars();
    m.showSnackBar(SnackBar(
        duration: const Duration(seconds: 1),
        content: Text(!isDone ? l.xpPlus(p.xp) : l.unchecked)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (!ref.watch(settingsProvider).hasValue) {
      return const Center(child: CircularProgressIndicator());
    }
    final cfg = ref.watch(prayerConfigProvider);

    if (!cfg.hasLocation) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.mosque_rounded,
                  size: 72, color: Color(0xFF16A34A)),
              const SizedBox(height: 16),
              Text(l.prayerAlarmsTitle,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                l.setLocationHint,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => showLocationSheet(context),
                icon: const Icon(Icons.location_on_rounded),
                label: Text(l.setMyLocation),
              ),
            ],
          ),
        ),
      );
    }

    final today = ref.watch(todayKeyProvider);
    final day = ref.watch(todayTimesProvider);
    final done = ref.watch(todayPrayerDoneProvider);
    final next = ref.watch(nextPrayerProvider);
    final alarms = ref.watch(alarmsProvider);
    final now = ref.watch(clockProvider).value ?? DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Card(
          child: ListTile(
            onTap: () => showLocationSheet(context),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            leading:
                const Icon(Icons.location_on_rounded, color: AppColors.orange),
            title: Text(locationLabel(l, cfg.locationName),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
                '${localizedPrayerMethod(l, cfg.method.name, cfg.method.label)}  •  ${madhabName(l, cfg.madhab)}',
                style: const TextStyle(fontSize: 12)),
            trailing: IconButton(
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => showSettingsSheet(context),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(l.prayersToday(done.length),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: done.length / 5,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          color: AppColors.orange,
          backgroundColor: AppColors.border,
        ),
        const SizedBox(height: 16),
        if (day == null)
          Text(l.noPrayerTimes,
              style: const TextStyle(color: AppColors.textSecondary))
        else ...[
          for (final p in Prayer.values)
            Builder(builder: (_) {
              final time = day[p];
              final isDone = done.contains(p.name);
              final isNext = next?.prayer == p && dayKey(next!.time) == today;
              final ac = cfg.alarm(p);
              final alarmOn = ac.on &&
                  alarms.any((x) => x.id == ac.alarmId && x.enabled);

              final alarmText = alarmOn
                  ? (ac.custom
                      ? l.dailyAlarmAt(clockText(l,
                          DateTime(2000, 1, 1, ac.customHour, ac.customMinute)))
                      : (ac.offset == 0
                          ? l.dailyAlarmAtAzan
                          : l.dailyAlarmBefore(ac.offset)))
                  : null;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding:
                      const EdgeInsetsDirectional.fromSTEB(12, 4, 8, 4),
                  // Card par tap: alarm ki settings (waqt, tone, mission)
                  onTap: () => showAlarmSheet(context, p),
                  leading: GestureDetector(
                    onTap: () =>
                        _toggle(context, ref, p, time, now, isDone, today),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? AppColors.orange : Colors.transparent,
                        border: Border.all(
                            color: isDone
                                ? AppColors.orange
                                : AppColors.textSecondary,
                            width: 2),
                      ),
                      child: isDone
                          ? const Icon(Icons.check_rounded,
                              color: Colors.white, size: 20)
                          : null,
                    ),
                  ),
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(prayerName(l, p),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
                      // Arabic UI mein naam pehle hi Arabic hai
                      if (!context.isArabic) ...[
                        const SizedBox(width: 8),
                        Text(p.arabic,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 14)),
                      ],
                    ],
                  ),
                  subtitle: (isNext || alarmText != null)
                      ? Text.rich(
                          TextSpan(
                            children: [
                              if (isNext)
                                TextSpan(
                                  text: l.next,
                                  style: const TextStyle(
                                      color: AppColors.orange,
                                      fontWeight: FontWeight.w800),
                                ),
                              if (isNext && alarmText != null)
                                const TextSpan(text: '  •  '),
                              if (alarmText != null) TextSpan(text: alarmText),
                            ],
                          ),
                          style: const TextStyle(fontSize: 12),
                        )
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(clockText(l, time),
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color:
                                  isNext ? AppColors.orange : context.ink)),
                      const SizedBox(width: 4),
                      // Seedha on/off. Pehli dafa settings sheet khulti hai.
                      Switch(
                        value: alarmOn,
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                        onChanged: (v) {
                          if (ac.alarmId == null) {
                            showAlarmSheet(context, p);
                            return;
                          }
                          ref.read(prayerServiceProvider).setAlarmOn(p, v);
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l.sunriseNote(clockText(l, day.sunrise)),
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ],
    );
  }
}