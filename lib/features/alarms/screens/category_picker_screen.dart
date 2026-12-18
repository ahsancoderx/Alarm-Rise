import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../data/models/alarm_category.dart';
import '../../premium/premium_providers.dart';
import '../../premium/premium_screen.dart';
import '../../premium/premium_widgets.dart';
import 'alarm_edit_screen.dart';
import 'exercise_picker_screen.dart';

/// alarm_edit_screen.dart ke `_premiumCategories` jaisi hi rakhna.
const _premiumCategories = {
  AlarmCategory.fitness,
  AlarmCategory.hunt,
  AlarmCategory.sky,
};

class CategoryPickerScreen extends ConsumerWidget {
  const CategoryPickerScreen({super.key});

  void _open(BuildContext context, AlarmCategory c, bool premium) {
    if (_premiumCategories.contains(c) && !premium) {
      HapticFeedback.lightImpact();
      openPremium(context);
      return;
    }
    HapticFeedback.selectionClick();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => c == AlarmCategory.fitness
            ? const ExercisePickerScreen()
            : AlarmEditScreen(category: c),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final premium = ref.watch(isPremiumProvider);

    // Free pehle, Premium baad mein (enum ki tarteeb barqarar)
    final free = [
      for (final c in AlarmCategory.values)
        if (!_premiumCategories.contains(c)) c
    ];
    final pro = [
      for (final c in AlarmCategory.values)
        if (_premiumCategories.contains(c)) c
    ];

    var index = 0;
    Widget tile(AlarmCategory c) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _Appear(
            index: index++,
            child: _CategoryTile(
              category: c,
              locked: !premium && _premiumCategories.contains(c),
              onTap: () => _open(context, c, premium),
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.chooseAlarmType)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Text(l.whatWakeYou,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(l.pickMission,
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          _SectionHeader(
            title: l.sectionFree,
            count: free.length,
            color: const Color(0xFF16A34A),
            icon: Icons.bolt_rounded,
          ),
          for (final c in free) tile(c),
          const SizedBox(height: 12),
          _SectionHeader(
            title: l.sectionPremium,
            count: pro.length,
            color: AppColors.gold,
            icon: Icons.workspace_premium_rounded,
            subtitle: premium ? null : l.proHint,
            onTap: premium ? null : () => openPremium(context),
          ),
          for (final c in pro) tile(c),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;
  final String? subtitle;
  final VoidCallback? onTap;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('$count',
                            style: TextStyle(
                                color: color,
                                fontSize: 12,
                                fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

/// Tiles ek ek karke fade aur slide hote hue aate hain.
class _Appear extends StatelessWidget {
  final int index;
  final Widget child;
  const _Appear({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + index * 60),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 22 * (1 - v)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _CategoryTile extends StatefulWidget {
  final AlarmCategory category;
  final bool locked;
  final VoidCallback onTap;
  const _CategoryTile({
    required this.category,
    required this.locked,
    required this.onTap,
  });

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = widget.category;
    final locked = widget.locked;

    return Listener(
      onPointerDown: (_) => setState(() => _down = true),
      onPointerUp: (_) => setState(() => _down = false),
      onPointerCancel: (_) => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOut,
        child: Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: locked
                  ? AppColors.gold.withValues(alpha: 0.55)
                  : Colors.transparent,
              width: 1.4,
            ),
          ),
          child: InkWell(
            onTap: widget.onTap,
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [
                    c.color.withValues(alpha: 0.14),
                    c.color.withValues(alpha: 0.0),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [c.color, c.color.withValues(alpha: 0.7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: c.color.withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Icon(c.icon, color: Colors.white, size: 30),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizedCategoryTitle(l, c),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            localizedCategorySubtitle(l, c),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13,
                                height: 1.25,
                                color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (locked)
                      const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PremiumBadge(small: true),
                          SizedBox(height: 6),
                          Icon(Icons.lock_rounded,
                              size: 18, color: AppColors.gold),
                        ],
                      )
                    else
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 16, color: c.color),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}