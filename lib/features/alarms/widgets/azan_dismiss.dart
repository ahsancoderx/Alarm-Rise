import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../core/services/tone_catalog.dart';

/// Namaz alarm ki screen: azan bajti hai, khatam hote hi alarm khud band.
/// Stop dabane par bhi band ho jata hai.
class AzanDismiss extends StatefulWidget {
  final String title; // 'Fajr'
  final String tone;
  final VoidCallback onDone;

  const AzanDismiss({
    super.key,
    required this.title,
    required this.tone,
    required this.onDone,
  });

  @override
  State<AzanDismiss> createState() => _AzanDismissState();
}

class _AzanDismissState extends State<AzanDismiss> {
  static const _accent = Color(0xFF16A34A);
  static const _fallback = Duration(minutes: 5);

  Timer? _tick;
  Duration _total = _fallback;
  Duration _elapsed = Duration.zero;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final path = ToneCatalog.resolve(widget.tone);
    final player = AudioPlayer();
    try {
      await player.setSource(
        ToneCatalog.isDevicePath(path)
            ? DeviceFileSource(path)
            : AssetSource(path.replaceFirst('assets/', '')),
      );
      final d = await player.getDuration();
      if (d != null && d > Duration.zero) {
        _total = d + const Duration(seconds: 3);
      }
    } catch (_) {
      // duration na mile to 5 minute baad band hoga
    } finally {
      await player.dispose();
    }
    if (!mounted) return;
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed += const Duration(seconds: 1));
      if (_elapsed >= _total) _finish();
    });
    setState(() {});
  }

  void _finish() {
    if (_done) return;
    _done = true;
    _tick?.cancel();
    widget.onDone();
  }

  String _mmss(Duration d) {
    final left = d.isNegative ? Duration.zero : d;
    final m = left.inMinutes.toString().padLeft(2, '0');
    final s = (left.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_elapsed.inSeconds / _total.inSeconds).clamp(0.0, 1.0);

    return Column(
      children: [
        const SizedBox(height: 32),
        const Icon(Icons.mosque_rounded, size: 72, color: _accent),
        const SizedBox(height: 16),
        Text('${widget.title} azan',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Azan is playing. The alarm will stop when it ends.',
            textAlign: TextAlign.center),
        const SizedBox(height: 24),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          color: _accent,
        ),
        const SizedBox(height: 8),
        Text(_mmss(_total - _elapsed)),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 64,
          child: FilledButton(
            onPressed: _finish,
            style: FilledButton.styleFrom(
              backgroundColor: _accent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Stop',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }
}