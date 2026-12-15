import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/premium/premium_providers.dart';
import '../constants/app_colors.dart';
import '../locale/locale_provider.dart';
import '../utils/l10n_ext.dart';

Future<void> showLanguageSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const _LanguageSheet(),
  );
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final current =
        ref.watch(settingsMapProvider).value?['app_language'] ?? 'system';
    final items = [
      ('system', l.languageSystem),
      ('en', l.languageEnglish),
      ('ar', l.languageArabic),
    ];

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l.chooseLanguage,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
          for (final (code, label) in items)
            ListTile(
              title: Text(label),
              trailing: current == code
                  ? const Icon(Icons.check_circle_rounded,
                      color: AppColors.orange)
                  : null,
              onTap: () async {
                await setAppLanguage(ref, code);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// AppBar ke actions mein lagane ke liye.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.language,
      icon: const Icon(Icons.language_rounded),
      onPressed: () => showLanguageSheet(context),
    );
  }
}

/// Profile/Settings screen ke liye ListTile.
class LanguageTile extends ConsumerWidget {
  const LanguageTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final code = ref.watch(settingsMapProvider).value?['app_language'] ?? 'system';
    final current = switch (code) {
      'en' => l.languageEnglish,
      'ar' => l.languageArabic,
      _ => l.languageSystem,
    };
    return ListTile(
      leading: const Icon(Icons.language_rounded),
      title: Text(l.language),
      subtitle: Text(current),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => showLanguageSheet(context),
    );
  }
}