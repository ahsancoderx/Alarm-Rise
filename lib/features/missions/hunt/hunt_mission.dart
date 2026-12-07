import 'dart:io';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

import 'hunt_item.dart';

enum _Phase { aiming, scanning, failed, success }

class HuntMission extends StatefulWidget {
  /// Item sahi scan ho to yeh call hota hai (alarm band karne ke liye).
  final VoidCallback onSolved;

  /// Comma wali ids. null ya khali = sab items mein se random.
  final String? itemIds;

  const HuntMission({super.key, required this.onSolved, this.itemIds});

  @override
  State<HuntMission> createState() => _HuntMissionState();
}

class _HuntMissionState extends State<HuntMission>
    with SingleTickerProviderStateMixin {
  static const _accent = Color(0xFFF59E0B);
  static const _maxSkips = 3;

  final _random = Random();
  final _labeler = ImageLabeler(
    options: ImageLabelerOptions(confidenceThreshold: 0.5),
  );
  late final AnimationController _scanAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  CameraController? _camera;
  String? _cameraError;

  late final List<HuntItem> _pool = huntPool(widget.itemIds);
  late HuntItem _item;
  int _skipsLeft = _maxSkips;
  _Phase _phase = _Phase.aiming;
  XFile? _shot; // scan ke dauran dikhne wali photo
  String _message = '';

  @override
  void initState() {
    super.initState();
    _item = _randomItem();
    _initCamera();
  }

  @override
  void dispose() {
    _scanAnim.dispose();
    _camera?.dispose();
    _labeler.close();
    super.dispose();
  }

  /// Selected items (pool) mein se random item.
  HuntItem _randomItem({String? except}) {
    HuntItem next;
    do {
      next = _pool[_random.nextInt(_pool.length)];
    } while (next.id == except && _pool.length > 1);
    return next;
  }

  Future<void> _initCamera() async {
    try {
      final cams = await availableCameras();
      final back = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cams.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _camera = controller);
    } catch (_) {
      if (mounted) {
        setState(() => _cameraError =
            'Camera nahi khul saka. Permission do aur dobara try karo.');
      }
    }
  }

  /// Dusra item dikhata hai (sirf _maxSkips dafa).
  void _skip() {
    if (_skipsLeft == 0 || _pool.length < 2 || _phase != _Phase.aiming) return;
    setState(() {
      _item = _randomItem(except: _item.id);
      _skipsLeft--;
      _message = '';
    });
  }

  Future<void> _scan() async {
    final cam = _camera;
    if (cam == null || !cam.value.isInitialized || _phase != _Phase.aiming) {
      return;
    }

    try {
      final shot = await cam.takePicture();
      if (!mounted) return;
      setState(() {
        _shot = shot;
        _phase = _Phase.scanning;
        _message = '';
      });

      final started = DateTime.now();
      final labels = await _labeler.processImage(
        InputImage.fromFilePath(shot.path),
      );

      // Animation kam az kam 1.2 second dikhe, chahe ML Kit jaldi ho jaye.
      final took = DateTime.now().difference(started);
      const minShow = Duration(milliseconds: 1200);
      if (took < minShow) await Future.delayed(minShow - took);
      if (!mounted) return;

      final names = labels.map((l) => l.label.toLowerCase()).toList();
      // Test ke liye: console mein dekhen ML Kit ne kya pehchana.
      debugPrint('HUNT target=${_item.id} labels=$names');

      if (names.any(_item.keywords.contains)) {
        setState(() => _phase = _Phase.success);
        await Future.delayed(const Duration(milliseconds: 900));
        if (mounted) widget.onSolved();
      } else {
        final seen = labels.take(2).map((l) => l.label).join(', ');
        setState(() {
          _phase = _Phase.failed;
          _message = seen.isEmpty
              ? 'Kuch pehchana nahi gaya. Cheez ke qareeb ja kar try karo.'
              : 'Yeh $seen lag raha hai, ${_item.name} nahi.';
        });
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          setState(() {
            _phase = _Phase.aiming;
            _shot = null;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _phase = _Phase.aiming;
          _shot = null;
          _message = 'Scan fail hua, dobara try karo.';
        });
      }
    }
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final canScan = _camera != null && _phase == _Phase.aiming;
    final canSkip =
        _skipsLeft > 0 && _pool.length > 1 && _phase == _Phase.aiming;

    return PopScope(
      canPop: false, // alarm back button se band na ho
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _targetCard(),
                const SizedBox(height: 16),
                Expanded(child: _cameraArea()),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: canScan ? _scan : null,
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: Text('Scan ${_item.name}'),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: canSkip ? _skip : null,
                  icon: const Icon(Icons.skip_next_rounded),
                  label: Text('Item skip karo ($_skipsLeft baqi)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Upar wala card: kaun si cheez dhoondni hai.
  Widget _targetCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent, width: 2),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            height: 84,
            child: Image.asset(
              _item.asset,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Center(
                child: Text(_item.emoji, style: const TextStyle(fontSize: 56)),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Yeh cheez dhoondo', style: TextStyle(fontSize: 13)),
                const SizedBox(height: 4),
                Text(
                  _item.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cameraArea() {
    final borderColor = switch (_phase) {
      _Phase.success => Colors.green,
      _Phase.failed => Colors.redAccent,
      _ => _accent,
    };

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: borderColor, width: 3),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _preview(),
            if (_shot != null)
              Image.file(File(_shot!.path), fit: BoxFit.cover),
            if (_phase == _Phase.scanning) _scanningOverlay(),
            if (_phase == _Phase.success)
              _resultOverlay(
                color: Colors.green,
                icon: Icons.check_circle_rounded,
                text: '${_item.name} mil gayi! Alarm band',
              ),
            if (_phase == _Phase.failed)
              _resultOverlay(
                color: Colors.redAccent,
                icon: Icons.cancel_rounded,
                text: _message,
              ),
            if (_phase == _Phase.aiming && _message.isNotEmpty)
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(10),
                  color: Colors.black54,
                  child: Text(_message,
                      style: const TextStyle(color: Colors.white)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _preview() {
    if (_cameraError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_cameraError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() => _cameraError = null);
                  _initCamera();
                },
                child: const Text('Dobara try karo'),
              ),
            ],
          ),
        ),
      );
    }
    final cam = _camera;
    if (cam == null) {
      return const Center(child: CircularProgressIndicator());
    }
    // Portrait mein preview poori jagah bhare (cover).
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: cam.value.previewSize!.height,
        height: cam.value.previewSize!.width,
        child: CameraPreview(cam),
      ),
    );
  }

  /// Scan ke dauran: andhera parda + upar neeche chalti line + text.
  Widget _scanningOverlay() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(color: Colors.black38),
        AnimatedBuilder(
          animation: _scanAnim,
          builder: (_, _) => Align(
            alignment: Alignment(0, _scanAnim.value * 2 - 1),
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: _accent,
                boxShadow: [
                  BoxShadow(color: _accent, blurRadius: 18, spreadRadius: 2),
                ],
              ),
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 14),
              Text(
                '${_item.name} scan ho rahi hai...',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _resultOverlay({
    required Color color,
    required IconData icon,
    required String text,
  }) {
    return Container(
      color: color.withValues(alpha: 0.55),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 72),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}