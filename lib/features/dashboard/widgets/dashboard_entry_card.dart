import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../core/utils/rewards_logic.dart';
import '../../../data/database/app_database.dart';
import '../../rewards/providers/rewards_providers.dart';

/// Home par chhota card: pichle 7 din ke XP ke bars aur "View full report".
class DashboardEntryCard extends ConsumerWidget {
  const DashboardEntryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final events = ref.watch(xpEventsProvider).value ?? const <XpEventRow>[];
    final today = DateTime.parse(ref.watch(todayKeyProvider));

    final xpBy = <String, int>{};
    for (final e in events) {
      xpBy[e.day] = (xpBy[e.day] ?? 0) + e.xp;
    }
    final values = [
      for (var i = 6; i >= 0; i--)
        xpBy[dayKey(DateTime(today.year, today.month, today.day - i))] ?? 0
    ];
    final total = values.fold<int>(0, (a, b) => a + b);
    final maxV = values.fold<int>(1, (m, v) => v > m ? v : m);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/dashboard'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.yourProgress,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(l.last7Days(fmtNum(total)),
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(l.viewFullReport,
                            style: const TextStyle(
                                color: AppColors.orange,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded,
                            size: 16, color: AppColors.orange),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                height: 64,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < values.length; i++)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 4),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: values[i] / maxV),
                          duration: Duration(milliseconds: 600 + i * 60),
                          curve: Curves.easeOutCubic,
                          builder: (context, v, _) => Container(
                            width: 10,
                            height: 6 + 58 * v,
                            decoration: BoxDecoration(
                              color: values[i] == 0
                                  ? AppColors.border
                                  : AppColors.orange,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}