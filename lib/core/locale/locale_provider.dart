import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/database/database_provider.dart';
import '../../features/premium/premium_providers.dart';

/// null = phone ki language follow karo.
final localeProvider = Provider<Locale?>((ref) {
  final code = ref.watch(settingsMapProvider).value?['app_language'];
  if (code == null || code.isEmpty || code == 'system') return null;
  return Locale(code);
});

Future<void> setAppLanguage(WidgetRef ref, String code) =>
    ref.read(databaseProvider).setSetting('app_language', code);