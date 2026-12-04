import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/motivation_bank.dart';
import '../../../data/database/database_provider.dart';

const _green = Color(0xFF16A34A);
const _red = Color(0xFFEF4444);

class TypingMission extends ConsumerStatefulWidget {
  final int hour; // alarm ka waqt, isi se line ka slot chunta hai
  final int lines;
  final VoidCallback onSolved;

  const TypingMission({
    super.key,
    required this.hour,
    required this.lines,
    required this.onSolved,
  });

  @override
  ConsumerState<TypingMission> createState() => _TypingMissionState();
}

class _TypingMissionState extends ConsumerState<TypingMission>
    with SingleTickerProviderStateMixin {
  static const _soundKey = 'typing_sound';

  late final List<String> _lines;
  final _controller = TextEditingController();
  final _focus = FocusNode();
  late final AnimationController _shake;

  int _index = 0;
  int _prevLen = 0;
  bool _sound = true;
  bool _finished = false;

  String get _target => _lines[_index];

  @override
  void initState() {
    super.initState();
    _lines = MotivationBank.pick(widget.hour, widget.lines);
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _loadSound();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    _shake.dispose();
    super.dispose();
  }

  Future<void> _loadSound() async {
    final s = await ref.read(databaseProvider).getSettings();
    if (mounted) setState(() => _sound = s[_soundKey] != '0');
  }

  Future<void> _toggleSound() async {
    final next = !_sound;
    setState(() => _sound = next);
    if (next) SystemSound.play(SystemSoundType.click);
    await ref.read(databaseProvider).setSetting(_soundKey, next ? '1' : '0');
  }

  int _correctPrefix(String typed) {
    final t = _target.toLowerCase();
    final v = typed.toLowerCase();
    var n = 0;
    while (n < v.length && n < t.length && v[n] == t[n]) {
      n++;
    }
    return n;
  }

  void _onChanged(String v) {
    if (_finished) return;
    final grew = v.length > _prevLen;
    _prevLen = v.length;

    if (grew) {
      final i = v.length - 1;
      final ok = i < _target.length &&
          v[i].toLowerCase() == _target[i].toLowerCase();
      if (ok) {
        if (_sound) SystemSound.play(SystemSoundType.click);
        HapticFeedback.selectionClick();
      } else {
        HapticFeedback.heavyImpact();
        _shake.forward(from: 0);
      }
    }
    setState(() {});

    if (v.length == _target.length &&
        v.toLowerCase() == _target.toLowerCase()) {
      _lineDone();
    }
  }

  Future<void> _lineDone() async {
    HapticFeedback.mediumImpact();
    if (_index == _lines.length - 1) {
      setState(() => _finished = true);
      _focus.unfocus();
      await Future.delayed(const Duration(milliseconds: 900));
      if (mounted) widget.onSolved();
    } else {
      await Future.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      setState(() {
        _index++;
        _controller.clear();
        _prevLen = 0;
      });
      _focus.requestFocus();
    }
  }

  Widget _targetText() {
    final typed = _controller.text;
    final target = _target;
    final spans = <InlineSpan>[];

    for (var i = 0; i < target.length; i++) {
      final ch = target[i];
      TextStyle style;
      if (i < typed.length) {
        final ok = typed[i].toLowerCase() == ch.toLowerCase();
        style = ok
            ? const TextStyle(color: _green)
            : TextStyle(
                color: _red,
                backgroundColor: _red.withValues(alpha: 0.18),
              );
      } else if (i == typed.length) {
        style = TextStyle(
          color: AppColors.orange,
          backgroundColor: AppColors.orange.withValues(alpha: 0.18),
          decoration: TextDecoration.underline,
          decorationColor: AppColors.orange,
          decorationThickness: 2,
        );
      } else {
        style = const TextStyle(color: AppColors.textSecondary);
      }
      spans.add(TextSpan(text: ch, style: style));
    }

    return Text.rich(
      TextSpan(children: spans),
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.5,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _finished
        ? 1.0
        : (_index + _correctPrefix(_controller.text) / _target.length) /
            _lines.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              _finished ? 'Done!' : 'Line ${_index + 1} of ${_lines.length}',
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            IconButton(
              onPressed: _toggleSound,
              tooltip: _sound ? 'Turn typing sound off' : 'Turn typing sound on',
              icon: Icon(
                _sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                color: _sound ? AppColors.orange : AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: progress),
          duration: const Duration(milliseconds: 220),
          builder: (_, v, _) => ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: v,
              minHeight: 8,
              backgroundColor: AppColors.border,
              color: _finished ? _green : AppColors.orange,
            ),
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0.08, 0),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: _finished
              ? Container(
                  key: const ValueKey('done'),
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.4, end: 1),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.elasticOut,
                        builder: (_, v, child) =>
                            Transform.scale(scale: v, child: child),
                        child: const Icon(Icons.check_circle_rounded,
                            size: 88, color: _green),
                      ),
                      const SizedBox(height: 12),
                      const Text("You're awake. Great job!",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800)),
                    ],
                  ),
                )
              : AnimatedBuilder(
                  key: ValueKey(_index),
                  animation: _shake,
                  builder: (_, child) {
                    final t = _shake.value;
                    final dx = (t == 0 || t == 1)
                        ? 0.0
                        : 8 * (1 - t) * ((t * 12).floor().isEven ? 1 : -1);
                    return Transform.translate(
                        offset: Offset(dx, 0), child: child);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: _targetText(),
                  ),
                ),
        ),
        const SizedBox(height: 14),
        if (!_finished) ...[
          TextField(
            controller: _controller,
            focusNode: _focus,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            enableInteractiveSelection: false,
            contextMenuBuilder: (_, _) => const SizedBox.shrink(),
            textCapitalization: TextCapitalization.none,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            inputFormatters: [
              // Paste / bulk text rok deta hai
              TextInputFormatter.withFunction((old, nu) =>
                  nu.text.length - old.text.length > 2 ? old : nu),
            ],
            onChanged: _onChanged,
            decoration: InputDecoration(
              hintText: 'Start typing here...',
              filled: true,
              fillColor: AppColors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Type the line exactly. Capital letters do not matter.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ],
    );
  }
}