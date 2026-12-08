
import 'dart:io';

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

  static const fallbackAsset = 'assets/tones/alarm_1.mp3';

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

  static const builtIn = <Tone>[
    // Sounds
    Tone('assets/tones/alarm_1.mp3', 'Classic Alarm', 'Sounds'),
    Tone('assets/tones/alarm_2.mp3', 'Digital Beep', 'Sounds'),
    Tone('assets/tones/rooster.mp3', 'Rooster', 'Sounds'),

    // Music
    Tone('assets/tones/music_1.mp3', 'Morning Piano', 'Music'),
    Tone('assets/tones/music_2.mp3', 'Soft Guitar', 'Music'),

    // Nature
    // Tone('assets/tones/forest.mp3', 'Forest', 'Nature'),
    // Tone('assets/tones/wind.mp3', 'Gentle Wind', 'Nature'),

    // Birds
    // Tone('assets/tones/birds_1.mp3', 'Morning Birds', 'Birds'),
    // Tone('assets/tones/sparrow.mp3', 'Sparrow', 'Birds'),

    // Rain & Water
    // Tone('assets/tones/rain.mp3', 'Light Rain', 'Rain & Water'),
    // Tone('assets/tones/stream.mp3', 'Stream', 'Rain & Water'),

    // Calm
    // Tone('assets/tones/calm_1.mp3', 'Peaceful', 'Calm'),
    // Tone('assets/tones/calm_2.mp3', 'Soft Chimes', 'Calm'),

    // Energetic
    // Tone('assets/tones/energy_1.mp3', 'Wake Up Beat', 'Energetic'),
    // Tone('assets/tones/energy_2.mp3', 'Power Up', 'Energetic'),

    // Classic
    // Tone('assets/tones/bell.mp3', 'Old Bell', 'Classic'),
    // Tone('assets/tones/ring.mp3', 'Phone Ring', 'Classic'),

    // Islamic
    // Tone('assets/tones/azan_1.mp3', 'Azan', 'Islamic'),
    // Tone('assets/tones/nasheed.mp3', 'Nasheed', 'Islamic'),

    // Funny
    // Tone('assets/tones/funny_1.mp3', 'Silly Horn', 'Funny'),
    // Tone('assets/tones/funny_2.mp3', 'Cartoon Wake', 'Funny'),
  ];

  static const _audioExt = {
    '.mp3',
    '.m4a',
    '.wav',
    '.ogg',
    '.aac',
    '.flac',
  };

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
  /// Currently Fajr and other prayers use the same Azan file.
  static String azanFor({required bool fajr}) {
    if (fajr) {
      return 'assets/tones/azan_1.mp3';
    }

    return 'assets/tones/azan_1.mp3';
  }

  /// Tone ka display name return karta hai.
  static String displayName(String path) {
    for (final t in builtIn) {
      if (t.path == path) return t.name;
    }

    return p
        .basenameWithoutExtension(path)
        .replaceAll(RegExp(r'[_-]+'), ' ')
        .trim();
  }

  /// Alarm schedule karte waqt use hota hai.
  /// Device file delete ho gayi ho to fallback tone bajegi.
  static String resolve(String path) {
    if (!isDevicePath(path)) return path;

    return File(path).existsSync() ? path : fallbackAsset;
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
        .where(
          (e) =>
              e is File &&
              _audioExt.contains(
                p.extension(e.path).toLowerCase(),
              ),
        )
        .toList();

    files.sort((a, b) => a.path.compareTo(b.path));

    return [
      for (final f in files)
        Tone(
          f.path,
          displayName(f.path),
          deviceCategory,
        ),
    ];
  }

  /// Picker ki file ko app ki apni directory mein copy karta hai.
  static Future<String> importFile(String sourcePath) async {
    final dir = await _dir();

    final safe = p
        .basename(sourcePath)
        .replaceAll(RegExp(r'[^A-Za-z0-9._ -]'), '_');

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
