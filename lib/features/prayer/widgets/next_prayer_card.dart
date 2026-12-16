import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../home/providers/clock_provider.dart';
import '../models/prayer.dart';
import '../models/prayer_l10n.dart';
import '../providers/prayer_providers.dart';

String _until(AppL10n l, Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h > 0) return l.countdownHoursMinutes(h, m);
  if (m > 0) return l.countdownMinutes(m);
  return l.now;
}

class NextPrayerCard extends ConsumerWidget {
  const NextPrayerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final cfg = ref.watch(prayerConfigProvider);
    final next = ref.watch(nextPrayerProvider);
    final now = ref.watch(clockProvider).value ?? DateTime.now();

    if (!cfg.hasLocation) {
      return Card(
        child: ListTile(
          onTap: () => context.go('/routine'),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          leading: const Icon(Icons.mosque_rounded, color: AppColors.orange),
          title: Text(l.setLocationForTimes,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: const Icon(Icons.chevron_right_rounded),
        ),
      );
    }
    if (next == null) return const SizedBox.shrink();

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.go('/routine'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(next.prayer.icon, color: AppColors.orange),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.nextPrayer,
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            letterSpacing: context.ls(1.2),
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                        '${prayerName(l, next.prayer)}  ${clockText(l, next.time)}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Text(_until(l, next.time.difference(now)),
                  style: const TextStyle(
                      color: AppColors.orange, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}