import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Ek alarm tone. path = 'assets/tones/x.mp3' ya device file ka poora path.
class Tone {
  final String path;
  final String name;
  final String category;

  const Tone(this.path, this.name, this.category);

  bool get isDevice => ToneCatalog.isDevicePath(path);
}

class ToneCatalog {
  ToneCatalog._();

  static const fallbackAsset = 'assets/tones/digital-alarm-buzzer.wav';

  static const azanAsset = 'assets/tones/azan.mp3';
  static const fajrAzanAsset = 'assets/tones/fajar.mp3';

  /// Screen par sections isi tarteeb se dikhenge.
  /// Jis category mein koi tone na ho, woh screen par nahi dikhti.
  static const categories = [
    'Sounds',
    'Music',
    'Nature',
    'Birds',
    'Rain & Water',
    'Calm',
    'Energetic',
    'Classic',
    'Islamic',
    'Funny',
  ];

  static const deviceCategory = 'My device';

  /// Yahan naam aur category apni marzi ki rakh sakte ho.
  /// Jo file yahan nahi, magar folder mein hai, wo khud add ho jati hai.
  static const builtIn = <Tone>[
    // Sounds
    Tone('assets/tones/digital-alarm-buzzer.wav', 'Digital Buzzer', 'Sounds'),
    Tone('assets/tones/facility-alarm-sound.wav', 'Facility Alarm', 'Sounds'),

    // Birds
    Tone('assets/tones/rooster.wav', 'Rooster', 'Birds'),
    Tone('assets/tones/rooster-crowing.wav', 'Rooster Crowing', 'Birds'),

    // Funny
    Tone('assets/tones/funny-alarm.mp3', 'Funny Alarm', 'Funny'),
    Tone('assets/tones/kitty-meow.wav', 'Kitty Meow', 'Funny'),
    Tone('assets/tones/kitty-begging-meow.wav', 'Kitty Begging', 'Funny'),

    // Islamic
    Tone('assets/tones/azan.mp3', 'Azan', 'Islamic'),
    Tone('assets/tones/fajar.mp3', 'Fajr Azan', 'Islamic'),
    Tone('assets/tones/azan_salah.mp3', 'Azan Salah', 'Islamic'),

    // Nayi tones yahan add karo, jaise:
    // Tone('assets/tones/forest.mp3', 'Forest', 'Nature'),
  ];

  static const _audioExt = {
    '.mp3',
    '.m4a',
    '.wav',
    '.ogg',
    '.aac',
    '.flac',
  };

  // ---------------- Bundle check ----------------

  /// Bundle mein asal mein maujood files. null = abhi load nahi hua.
  static Set<String>? _bundled;
  static List<Tone> _extras = [];

  /// Bundle ki files padhta hai. Kai baar bula sakte ho, sasta hai.
  static Future<void> init() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final files = manifest
          .listAssets()
          .where((a) =>
              a.startsWith('assets/tones/') &&
              _audioExt.contains(p.extension(a).toLowerCase()))
          .toSet();
      _bundled = files;

      final known = builtIn.map((t) => t.path).toSet();
      _extras = [
        for (final f in (files.toList()..sort()))
          if (!known.contains(f)) Tone(f, _prettyName(f), _guessCategory(f)),
      ];

      if (kDebugMode) {
        debugPrint('Bundled tones: $files');
        for (final t in builtIn) {
          if (!files.contains(t.path)) {
            debugPrint('MISSING TONE FILE: ${t.path}');
          }
        }
      }
    } catch (e) {
      debugPrint('ToneCatalog.init failed: $e');
      _bundled = null;
      _extras = [];
    }
  }

  static bool isBundled(String path) =>
      _bundled == null || _bundled!.contains(path);

  /// Screen par dikhane wali saari tones (sirf wo jin ki file maujood hai).
  static List<Tone> get all => [
        for (final t in builtIn)
          if (isBundled(t.path)) t,
        ..._extras,
      ];

  /// Aisi tone jo pakka maujood ho.
  static String get safeFallback {
    if (isBundled(fallbackAsset)) return fallbackAsset;
    final list = all;
    return list.isNotEmpty ? list.first.path : fallbackAsset;
  }

  static String _prettyName(String path) {
    final words = p
        .basenameWithoutExtension(path)
        .replaceAll(RegExp(r'[_-]+'), ' ')
        .trim()
        .split(' ')
        .where((w) => w.isNotEmpty);
    return words.map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
  }

  static String _guessCategory(String path) {
    final n = p.basenameWithoutExtension(path).toLowerCase();
    if (n.contains('azan') ||
        n.contains('adhan') ||
        n.contains('fajar') ||
        n.contains('fajr') ||
        n.contains('salah') ||
        n.contains('nasheed')) {
      return 'Islamic';
    }
    if (n.contains('music') || n.contains('piano') || n.contains('guitar')) {
      return 'Music';
    }
    if (n.contains('bird') ||
        n.contains('sparrow') ||
        n.contains('rooster')) {
      return 'Birds';
    }
    if (n.contains('rain') || n.contains('water') || n.contains('stream')) {
      return 'Rain & Water';
    }
    if (n.contains('forest') || n.contains('wind') || n.contains('nature')) {
      return 'Nature';
    }
    if (n.contains('calm') || n.contains('chime')) return 'Calm';
    if (n.contains('energy') || n.contains('beat')) return 'Energetic';
    if (n.contains('funny') || n.contains('meow')) return 'Funny';
    return 'Sounds';
  }

  // ---------------- Helpers ----------------

  /// Check whether tone is stored on device.
  static bool isDevicePath(String path) {
    return !path.startsWith('assets/');
  }

  /// Check whether selected tone is Azan.
  static bool isAzan(String path) {
    final name = displayName(path).toLowerCase();
    return name.contains('azan') || name.contains('adhan');
  }

  /// Returns the Azan tone path for a prayer.
  static String azanFor({required bool fajr}) {
    final want = fajr ? fajrAzanAsset : azanAsset;
    return isBundled(want) ? want : safeFallback;
  }

  /// Tone ka display name return karta hai.
  static String displayName(String path) {
    for (final t in builtIn) {
      if (t.path == path) return t.name;
    }
    for (final t in _extras) {
      if (t.path == path) return t.name;
    }

    return p
        .basenameWithoutExtension(path)
        .replaceAll(RegExp(r'[_-]+'), ' ')
        .trim();
  }

  /// Alarm schedule karte waqt use hota hai.
  /// File maujood na ho to safe tone bajegi, alarm chup nahi rahega.
  static String resolve(String path) {
    if (!isDevicePath(path)) {
      return isBundled(path) ? path : safeFallback;
    }
    return File(path).existsSync() ? path : safeFallback;
  }

  static Future<Directory> _dir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'tones'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// App ke andar copy ki hui device tones.
  static Future<List<Tone>> deviceTones() async {
    final dir = await _dir();

    final files = await dir
        .list()
        .where((e) =>
            e is File && _audioExt.contains(p.extension(e.path).toLowerCase()))
        .toList();

    files.sort((a, b) => a.path.compareTo(b.path));

    return [
      for (final f in files) Tone(f.path, displayName(f.path), deviceCategory),
    ];
  }

  /// Picker ki file ko app ki apni directory mein copy karta hai.
  static Future<String> importFile(String sourcePath) async {
    final dir = await _dir();

    final safe =
        p.basename(sourcePath).replaceAll(RegExp(r'[^A-Za-z0-9._ -]'), '_');

    final dest = p.join(dir.path, safe);
    await File(sourcePath).copy(dest);
    return dest;
  }

  /// App ki copy ki hui device tone delete karta hai.
  static Future<void> deleteDevice(String path) async {
    final f = File(path);
    if (await f.exists()) {
      await f.delete();
    }
  }
}