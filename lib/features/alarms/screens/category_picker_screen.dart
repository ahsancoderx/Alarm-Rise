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
    const items = AlarmCategory.values;
    final premium = ref.watch(isPremiumProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.chooseAlarmType)),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.whatWakeYou,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(l.pickMission,
                      style: const TextStyle(color: AppColors.textSecondary)),
                  if (!premium) ...[
                    const SizedBox(height: 14),
                    _ProHint(onTap: () => openPremium(context)),
                  ],
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.95,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final c = items[i];
                  final locked = !premium && _premiumCategories.contains(c);
                  return _Appear(
                    index: i,
                    child: _CategoryTile(
                      category: c,
                      locked: locked,
                      onTap: () => _open(context, c, premium),
                    ),
                  );
                },
                childCount: items.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tiles ek ek karke fade aur scale hote hue aate hain.
class _Appear extends StatelessWidget {
  final int index;
  final Widget child;
  const _Appear({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 22 * (1 - v)),
          child: Transform.scale(scale: 0.94 + 0.06 * v, child: child),
        ),
      ),
      child: child,
    );
  }
}

class _ProHint extends StatelessWidget {
  final VoidCallback onTap;
  const _ProHint({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              AppColors.gold.withValues(alpha: 0.18),
              AppColors.orange.withValues(alpha: 0.10),
            ],
          ),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
        ),
        child: Row(
          children: [
            const PremiumBadge(),
            const SizedBox(width: 10),
            Expanded(
              child: Text(context.l10n.proHint,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary),
          ],
        ),
      ),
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
        scale: _down ? 0.96 : 1,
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
            child: Stack(
              children: [
                // Halka rang ka gola, corner mein
                PositionedDirectional(
                  end: -26,
                  top: -26,
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.color.withValues(alpha: 0.09),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              c.color.withValues(alpha: 0.24),
                              c.color.withValues(alpha: 0.10),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Icon(c.icon, color: c.color, size: 29),
                      ),
                      const Spacer(),
                      Text(
                        localizedCategoryTitle(l, c),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        localizedCategorySubtitle(l, c),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.25,
                            color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (locked)
                  const PositionedDirectional(
                    end: 10,
                    top: 10,
                    child: PremiumBadge(small: true),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}