import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/tone_catalog.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../premium/premium_providers.dart';
import '../../premium/premium_screen.dart';
import '../../premium/premium_widgets.dart';

/// Inn categories ki tones premium hain. Apne catalog ke naam se milao.
const premiumToneCategories = {
  'Music',
  'Nature',
  'Birds',
  'Rain & Water',
  'Calm',
};

/// Is path ki tone premium hai? (Phone se import ki hui tones free hain.)
/// Alarm edit screen ke `_save()` mein bhi yahi use hota hai.
bool isPremiumTonePath(String path) {
  final t = ToneCatalog.all.where((e) => e.path == path).firstOrNull;
  if (t == null) return false;
  return premiumToneCategories.contains(t.category) ||
      path.split('/').last.startsWith('premium_');
}

class TonePickerScreen extends ConsumerStatefulWidget {
  final String selected; // asset path ya device file ka path
  const TonePickerScreen({super.key, required this.selected});

  @override
  ConsumerState<TonePickerScreen> createState() => _TonePickerScreenState();
}

class _TonePickerScreenState extends ConsumerState<TonePickerScreen> {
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
    // Bundle ki asal files padho, phir list dobara banao
    ToneCatalog.init().then((_) {
      if (mounted) setState(() {});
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

  Future<void> _stopPreview() async {
    await _player.stop();
    if (mounted) setState(() => _playing = null);
  }

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _preview(Tone t) async {
    final l = context.l10n;

    // Play dabane par tone select bhi ho jaye
    if (_selected != t.path) {
      HapticFeedback.selectionClick();
      setState(() => _selected = t.path);
    }

    if (_playing == t.path) {
      await _stopPreview();
      return;
    }
    await _player.stop();

    // Step 1: kya file app ke bundle mein hai?
    if (!t.isDevice) {
      try {
        final data = await rootBundle.load(t.path);
        debugPrint('OK bundle: ${t.path} (${data.lengthInBytes} bytes)');
      } catch (e) {
        debugPrint('NOT IN BUNDLE: ${t.path} -> $e');
        if (mounted) setState(() => _playing = null);
        _toast(l.fileNotInApp(t.path.split('/').last));
        return;
      }
    }

    // Step 2: play
    try {
      final source = t.isDevice
          ? DeviceFileSource(t.path)
          : AssetSource(t.path.replaceFirst('assets/', ''));
      await _player.play(source);
      if (mounted) setState(() => _playing = t.path);
    } catch (e) {
      debugPrint('PLAY FAILED: ${t.path} -> $e');
      if (mounted) setState(() => _playing = null);
      _toast(l.couldNotPlay);
    }
  }

  Future<void> _pickFromPhone() async {
    final l = context.l10n;
    await _stopPreview();
    try {
      final file = await FilePicker.pickFile(type: FileType.audio);
      final path = file?.path;
      if (file == null || path == null) return;
      final saved = await ToneCatalog.importFile(path);
      await _loadDevice();
      if (mounted) setState(() => _selected = saved);
    } catch (_) {
      _toast(l.couldNotAddFile);
    }
  }

  Future<void> _deleteDevice(Tone t) async {
    if (_playing == t.path) {
      await _player.stop();
      _playing = null;
    }
    await ToneCatalog.deleteDevice(t.path);
    if (_selected == t.path) _selected = ToneCatalog.safeFallback;
    await _loadDevice();
  }

  Future<void> _ok() async {
    final premium = ref.read(isPremiumProvider);
    if (!premium && isPremiumTonePath(_selected)) {
      HapticFeedback.lightImpact();
      await _stopPreview();
      if (mounted) openPremium(context);
      return;
    }
    await _player.stop();
    if (mounted) Navigator.of(context).pop(_selected);
  }

  void _select(Tone t) {
    HapticFeedback.selectionClick();
    setState(() => _selected = t.path);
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
    final l = context.l10n;
    final premium = ref.watch(isPremiumProvider);
    final lockedPick = !premium && isPremiumTonePath(_selected);
    final all = ToneCatalog.all;

    // Sirf wohi categories jin mein tones hon
    final cats = [
      for (final c in ToneCatalog.categories)
        if (all.any((t) => t.category == c)) c,
      ToneCatalog.deviceCategory,
    ];

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 90,
        leading: TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.orange),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel,
              style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        title: Text(l.alarmTone),
        centerTitle: true,
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.orange),
            onPressed: _ok,
            child: Text(l.ok,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category chips: tap karo to wahan scroll ho jaye
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: cats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final locked =
                    !premium && premiumToneCategories.contains(cats[i]);
                return ActionChip(
                  avatar: Icon(_iconFor(cats[i]),
                      size: 18, color: AppColors.orange),
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(localizedToneCategory(l, cats[i])),
                      if (locked) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.lock_rounded,
                            size: 12, color: AppColors.gold),
                      ],
                    ],
                  ),
                  labelStyle: const TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.w700,
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide(
                      color: AppColors.orange.withValues(alpha: 0.4)),
                  onPressed: () => _jumpTo(cats[i]),
                );
              },
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final c in cats) _section(c, premium, all),
                ],
              ),
            ),
          ),
          // Premium tone chuni ho aur user free ho: neeche hint
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            alignment: Alignment.bottomCenter,
            child: lockedPick
                ? _LockedBar(onUnlock: () {
                    _stopPreview();
                    openPremium(context);
                  })
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _section(String category, bool premium, List<Tone> all) {
    final l = context.l10n;
    final isDevice = category == ToneCatalog.deviceCategory;
    final tones = isDevice
        ? _device
        : all.where((t) => t.category == category).toList();
    final catPremium = !isDevice && premiumToneCategories.contains(category);

    return Column(
      key: _keys[category],
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 10),
          child: Row(
            children: [
              Text(localizedToneCategory(l, category),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              if (catPremium && !premium) ...[
                const SizedBox(width: 8),
                const PremiumBadge(),
              ],
            ],
          ),
        ),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1,
          children: [
            for (final t in tones) _tile(t, premium),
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.folder_open_rounded, size: 34, color: _accent),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                context.l10n.chooseFromPhone,
                maxLines: 2,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(Tone t, bool userPremium) {
    final l = context.l10n;
    final on = t.path == _selected;
    final playing = t.path == _playing;
    final proTone = !t.isDevice && isPremiumTonePath(t.path);
    final locked = proTone && !userPremium;

    final borderColor = on
        ? _accent
        : locked
            ? AppColors.gold.withValues(alpha: 0.6)
            : Colors.grey.withValues(alpha: 0.4);

    return AnimatedScale(
      scale: on ? 1.03 : 1,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _select(t),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: on ? _accent.withValues(alpha: 0.12) : null,
            border: Border.all(color: borderColor, width: on ? 2 : 1),
          ),
          child: Stack(
            children: [
              // Select check
              PositionedDirectional(
                top: 6,
                start: 6,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (c, a) =>
                      ScaleTransition(scale: a, child: c),
                  child: Icon(
                    on ? Icons.check_circle_rounded : Icons.circle_outlined,
                    key: ValueKey(on),
                    size: 20,
                    color: on ? _accent : Colors.grey,
                  ),
                ),
              ),
              // PRO tag (free user ko premium tone par)
              if (locked)
                const PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: PremiumBadge(small: true),
                ),
              // Device tone delete
              if (t.isDevice)
                PositionedDirectional(
                  top: 0,
                  end: 0,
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
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _select(t),
                        child: Center(
                          child: IconButton(
                            iconSize: 34,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints.tightFor(
                                width: 44, height: 44),
                            icon: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              transitionBuilder: (c, a) =>
                                  ScaleTransition(scale: a, child: c),
                              child: Icon(
                                playing
                                    ? Icons.stop_circle_rounded
                                    : Icons.play_circle_rounded,
                                key: ValueKey(playing),
                                color: _accent,
                              ),
                            ),
                            onPressed: () => _preview(t),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      localizedToneNameByPath(l, t.path),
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
      ),
    );
  }
}

class _LockedBar extends StatelessWidget {
  final VoidCallback onUnlock;
  const _LockedBar({required this.onUnlock});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 8, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              AppColors.gold.withValues(alpha: 0.2),
              AppColors.orange.withValues(alpha: 0.1),
            ],
          ),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            const Icon(Icons.lock_rounded, color: AppColors.gold, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(l.premiumToneHint,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w600)),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.orange),
              onPressed: onUnlock,
              child: Text(l.unlock,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}