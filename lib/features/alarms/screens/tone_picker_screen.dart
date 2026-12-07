import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/tone_catalog.dart';

class TonePickerScreen extends StatefulWidget {
  final String selected; // asset path ya device file ka path
  const TonePickerScreen({super.key, required this.selected});

  @override
  State<TonePickerScreen> createState() => _TonePickerScreenState();
}

class _TonePickerScreenState extends State<TonePickerScreen> {
  static const _accent = AppColors.orange;

  final _player = AudioPlayer();
  final _keys = <String, GlobalKey>{
    for (final c in ToneCatalog.categories) c: GlobalKey(),
    ToneCatalog.deviceCategory: GlobalKey(),
  };

  List<Tone> _device = [];
  late String _selected;
  String? _playing;

  @override
  void initState() {
    super.initState();
    _selected = widget.selected;
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = null);
    });
    _loadDevice();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadDevice() async {
    final list = await ToneCatalog.deviceTones();
    if (!mounted) return;
    setState(() => _device = list);
  }

  Future<void> _preview(Tone t) async {
    if (_playing == t.path) {
      await _player.stop();
      if (mounted) setState(() => _playing = null);
      return;
    }
    await _player.stop();
    try {
      final source = t.isDevice
          ? DeviceFileSource(t.path)
          : AssetSource(t.path.replaceFirst('assets/', ''));
      await _player.play(source);
      if (mounted) setState(() => _playing = t.path);
    } catch (_) {
      if (mounted) {
        setState(() => _playing = null);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not play this sound')),
        );
      }
    }
  }

  Future<void> _pickFromPhone() async {
    await _player.stop();
    if (mounted) setState(() => _playing = null);
    try {
      final file = await FilePicker.pickFile(type: FileType.audio);
      final path = file?.path;
      if (file == null || path == null) return;
      final saved = await ToneCatalog.importFile(path);
      await _loadDevice();
      if (mounted) setState(() => _selected = saved);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not add this file')),
        );
      }
    }
  }

  Future<void> _deleteDevice(Tone t) async {
    if (_playing == t.path) {
      await _player.stop();
      _playing = null;
    }
    await ToneCatalog.deleteDevice(t.path);
    if (_selected == t.path) _selected = ToneCatalog.fallbackAsset;
    await _loadDevice();
  }

  void _jumpTo(String category) {
    final ctx = _keys[category]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

   IconData _iconFor(String category) {
    switch (category) {
      case 'Music':
        return Icons.library_music_rounded;
      case 'Nature':
        return Icons.park_rounded;
      case 'Birds':
        return Icons.flutter_dash_rounded;
      case 'Rain & Water':
        return Icons.water_drop_rounded;
      case 'Calm':
        return Icons.spa_rounded;
      case 'Energetic':
        return Icons.bolt_rounded;
      case 'Classic':
        return Icons.alarm_rounded;
      case 'Islamic':
        return Icons.mosque_rounded;
      case 'Funny':
        return Icons.emoji_emotions_rounded;
      case ToneCatalog.deviceCategory:
        return Icons.phone_android_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sirf wohi categories jin mein tones hon
    final cats = [
      for (final c in ToneCatalog.categories)
        if (ToneCatalog.builtIn.any((t) => t.category == c)) c,
      ToneCatalog.deviceCategory,
    ];

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 90,
        leading: TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        title: const Text('Alarm tone'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_selected),
            child: const Text('OK',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category chips: tap karo to wahan scroll ho jaye
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: cats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ActionChip(
                avatar: Icon(_iconFor(cats[i]), size: 18),
                label: Text(cats[i]),
                onPressed: () => _jumpTo(cats[i]),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final c in cats) _section(c),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String category) {
    final isDevice = category == ToneCatalog.deviceCategory;
    final tones = isDevice
        ? _device
        : ToneCatalog.builtIn.where((t) => t.category == category).toList();

    return Column(
      key: _keys[category],
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 10),
          child: Text(category,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1,
          children: [
            for (final t in tones) _tile(t, category),
            if (isDevice) _addTile(),
          ],
        ),
      ],
    );
  }

  // "Choose from phone" wala tile
  Widget _addTile() {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: _pickFromPhone,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.4)),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open_rounded, size: 34, color: _accent),
            SizedBox(height: 6),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                'Choose from phone',
                maxLines: 2,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(Tone t, String category) {
    final on = t.path == _selected;
    final playing = t.path == _playing;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => setState(() => _selected = t.path),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: on ? _accent.withValues(alpha: 0.12) : null,
          border: Border.all(
            color: on ? _accent : Colors.grey.withValues(alpha: 0.4),
            width: on ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            // Select check
            Positioned(
              top: 6,
              left: 6,
              child: Icon(
                on ? Icons.check_circle_rounded : Icons.circle_outlined,
                size: 20,
                color: on ? _accent : Colors.grey,
              ),
            ),
            // Device tone delete
            if (t.isDevice)
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  iconSize: 18,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => _deleteDevice(t),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 24, 8, 8),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: IconButton(
                        iconSize: 42,
                        icon: Icon(
                          playing
                              ? Icons.stop_circle_rounded
                              : Icons.play_circle_rounded,
                          color: _accent,
                        ),
                        onPressed: () => _preview(t),
                      ),
                    ),
                  ),
                  Text(
                    t.name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}