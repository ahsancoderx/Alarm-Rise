import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../data/models/alarm.dart';
import '../providers/alarms_provider.dart';
import 'alarm_edit_screen.dart';
import 'category_picker_screen.dart';
import '../../premium/premium_providers.dart';
import '../../premium/premium_screen.dart';
import '../../premium/premium_widgets.dart';

class AlarmListScreen extends ConsumerWidget {
  const AlarmListScreen({super.key});

  void _openEditor(BuildContext context, Alarm alarm) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AlarmEditScreen(alarm: alarm),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final alarms = ref.watch(alarmsProvider);
    final premium = ref.watch(isPremiumProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.alarms)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const CategoryPickerScreen(),
          ),
        ),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.newAlarm,
            style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: alarms.isEmpty
          ? const _EmptyState()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              itemCount: alarms.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final alarm = alarms[i];

                return Dismissible(
                  key: ValueKey(alarm.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: AlignmentDirectional.centerEnd,
                    padding: const EdgeInsetsDirectional.only(end: 24),
                    decoration: BoxDecoration(
                      color: Colors.red.shade400,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.delete_rounded,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (_) =>
                      ref.read(alarmsProvider.notifier).remove(alarm.id),
                  child: _AlarmCard(
                    alarm: alarm,
                    onTap: () => _openEditor(context, alarm),

                    // Long press to test alarm mission
                    onLongPress: () {
                      context.go('/ring/${alarm.id}');
                    },

                    onToggle: () =>
                        ref.read(alarmsProvider.notifier).toggle(alarm.id),
                  ),
                );
              },
            ),
    );
  }
}

class _AlarmCard extends StatelessWidget {
  final Alarm alarm;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onToggle;

  const _AlarmCard({
    required this.alarm,
    required this.onTap,
    required this.onLongPress,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final dim = !alarm.enabled;
    final accent = dim ? AppColors.textSecondary : alarm.category.color;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 10, 16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(alarm.category.icon, color: accent, size: 25),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          alarm.timeText,
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            height: 1,
                            color: dim ? AppColors.textSecondary : null,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(
                            alarm.period,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: dim
                                  ? AppColors.textSecondary
                                  : AppColors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      [
                        alarm.repeatText,
                        alarm.missionText,
                        if (alarm.label.isNotEmpty) alarm.label,
                      ].join('  •  '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: alarm.enabled,
                onChanged: (_) => onToggle(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.alarm_add_rounded,
              size: 72,
              color: AppColors.orange,
            ),
            const SizedBox(height: 16),
            Text(
              l.noAlarmsYet,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              l.noAlarmsHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}