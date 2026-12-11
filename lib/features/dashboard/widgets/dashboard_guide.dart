import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../premium/premium_widgets.dart';

Future<void> showDashboardGuide(BuildContext context,
    {required VoidCallback onPremium}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _GuideSheet(onPremium: onPremium),
  );
}

class _Step {
  final IconData icon;
  final Color color;
  final String title;
  final String text;
  final bool pro;
  const _Step(this.icon, this.color, this.title, this.text, {this.pro = false});
}

const _steps = [
  _Step(
    Icons.tune_rounded,
    AppColors.orange,
    'Pick a period',
    'Switch between Day, Week and Month. Use the arrows to travel back in time.',
  ),
  _Step(
    Icons.dashboard_customize_rounded,
    Color(0xFF0EA5E9),
    'Explore one section at a time',
    'Tap a chip to open Alarms, Habits, Fitness or Prayers. No endless scrolling.',
  ),
  _Step(
    Icons.touch_app_rounded,
    Color(0xFF16A34A),
    'Tap to dig deeper',
    'Tap a bar to see that day. Tap a day on the activity map to open its timeline.',
  ),
  _Step(
    Icons.workspace_premium_rounded,
    AppColors.gold,
    'Unlock the full picture',
    'Premium adds smart insights, the activity map, every section, Month view and cloud backup.',
    pro: true,
  ),
];

class _GuideSheet extends StatefulWidget {
  final VoidCallback onPremium;
  const _GuideSheet({required this.onPremium});

  @override
  State<_GuideSheet> createState() => _GuideSheetState();
}

class _GuideSheetState extends State<_GuideSheet> {
  final _page = PageController();
  int _i = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _next() => _page.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );

  @override
  Widget build(BuildContext context) {
    final last = _i == _steps.length - 1;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(
          24, 12, 24, 16 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(
            height: 290,
            child: PageView.builder(
              controller: _page,
              itemCount: _steps.length,
              onPageChanged: (v) => setState(() => _i = v),
              itemBuilder: (_, i) => _StepPage(step: _steps[i]),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _steps.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _i ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == _i ? AppColors.orange : AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (last) ...[
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onPremium();
                },
                icon: const Icon(Icons.workspace_premium_rounded),
                label: const Text('See Premium',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Maybe later'),
            ),
          ] else
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Skip'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: _next,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Next',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  final _Step step;
  const _StepPage({required this.step});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.4, end: 1),
          duration: const Duration(milliseconds: 800),
          curve: Curves.elasticOut,
          builder: (_, s, child) => Transform.scale(scale: s, child: child),
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: step.color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(step.icon, size: 46, color: step.color),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(step.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 21, fontWeight: FontWeight.w800)),
            ),
            if (step.pro) ...[
              const SizedBox(width: 8),
              const PremiumBadge(),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(step.text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.4,
                  color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}