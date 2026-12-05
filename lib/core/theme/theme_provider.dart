import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/database_provider.dart';

final _themeSettingsProvider = StreamProvider<Map<String, String>>(
  (ref) => ref.watch(databaseProvider).watchSettings(),
);

/// Default: System. Choice `app_settings` mein `theme_mode` se save hoti hai.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final v = ref.watch(_themeSettingsProvider).value?['theme_mode'];
  return switch (v) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});

Future<void> setThemeMode(WidgetRef ref, ThemeMode mode) =>
    ref.read(databaseProvider).setSetting('theme_mode', mode.name);