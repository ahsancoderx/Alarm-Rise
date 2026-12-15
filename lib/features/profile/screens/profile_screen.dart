import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../core/widgets/language_picker.dart';
import '../../../data/database/database_provider.dart';
import '../../auth/screens/auth_screen.dart';
import '../../auth/services/auth_service.dart';
import '../../dashboard/widgets/dashboard_widgets.dart' show Reveal;
import '../../premium/premium_providers.dart';
import '../../premium/premium_screen.dart';

// TODO: apne asli links lagayein
const _privacyUrl = 'https://example.com/privacy';
const _termsUrl = 'https://example.com/terms';

const _red = Color(0xFFEF4444);
const _amber = Color(0xFFB45309);

void _push(BuildContext c, Widget w) =>
    Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));

void _snack(BuildContext c, String t) => ScaffoldMessenger.of(c)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(t)));

Future<bool?> _confirm(
  BuildContext c, {
  required String title,
  required String body,
  required String action,
}) {
  final l = c.l10n;
  return showDialog<bool>(
    context: c,
    builder: (d) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(l.cancel)),
        TextButton(
            onPressed: () => Navigator.pop(d, true),
            child: Text(action, style: const TextStyle(color: _red))),
      ],
    ),
  );
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final l = context.l10n;
    final ok = await _confirm(
      context,
      title: l.profileSignOutTitle,
      body: l.profileSignOutBody,
      action: l.profileSignOut,
    );
    if (ok == true) await AuthService.signOut();
  }

  Future<void> _delete(BuildContext context) async {
    final l = context.l10n;
    final ok = await _confirm(
      context,
      title: l.profileDeleteTitle,
      body: l.profileDeleteBody,
      action: l.profileDelete,
    );
    if (ok != true || !context.mounted) return;
    try {
      await AuthService.deleteAccount();
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      final m = AuthService.message(e, context.l10n);
      if (m.isNotEmpty) _snack(context, m);
    } catch (_) {
      if (context.mounted) _snack(context, context.l10n.errorGeneric);
    }
  }

  Future<void> _open(BuildContext context, String url) async {
    final ok = await launchUrl(Uri.parse(url),
        mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      _snack(context, context.l10n.profileLinkError);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(authStateProvider).value;
    final premium = ref.watch(isPremiumProvider);
    final settings =
        ref.watch(settingsMapProvider).value ?? const <String, String>{};
    final typingSound = settings['typing_sound'] != '0';

    var i = 0;
    Widget r(Widget w) => Reveal(index: i++, child: w);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.profileTitle),
        actions: const [LanguageButton()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            r(user == null
                ? _SignedOutCard(
                    onSignIn: () => _push(context, const AuthScreen()),
                    onRegister: () => _push(
                        context, const AuthScreen(startOnRegister: true)),
                  )
                : _AccountCard(user: user, premium: premium)),
            const SizedBox(height: 16),
            r(_PremiumCard(
              active: premium,
              onTap: () => _push(context, const PremiumScreen()),
            )),
            const SizedBox(height: 24),
            r(_Group(
              title: l.profileAppearance,
              children: const [_ThemeSelector()],
            )),
            const SizedBox(height: 20),
            r(_Group(title: l.profilePreferences, children: [
              _Tile(
                icon: Icons.keyboard_rounded,
                color: const Color(0xFF6366F1),
                title: l.profileTypingSound,
                trailing: Switch(
                  value: typingSound,
                  onChanged: (v) => ref
                      .read(databaseProvider)
                      .setSetting('typing_sound', v ? '1' : '0'),
                ),
                onTap: () => ref
                    .read(databaseProvider)
                    .setSetting('typing_sound', typingSound ? '0' : '1'),
              ),
              _Tile(
                icon: Icons.notifications_active_rounded,
                color: AppColors.orange,
                title: l.profileNotifications,
                subtitle: l.profileNotificationsSub,
                onTap: openAppSettings,
              ),
            ])),
            const SizedBox(height: 20),
            r(_Group(title: l.profileSubscription, children: [
              _Tile(
                icon: Icons.workspace_premium_rounded,
                color: AppColors.gold,
                title: premium ? l.profilePremiumActive : l.goPremium,
                onTap: () => _push(context, const PremiumScreen()),
              ),
              _Tile(
                icon: Icons.restore_rounded,
                color: const Color(0xFF0EA5E9),
                title: l.profileRestore,
                onTap: () {
                  ref.read(purchaseProvider.notifier).restore();
                  _snack(context, l.profileRestoring);
                },
              ),
            ])),
            const SizedBox(height: 20),
            r(_Group(title: l.profileSupport, children: [
              _Tile(
                icon: Icons.privacy_tip_rounded,
                color: const Color(0xFF14B8A6),
                title: l.profilePrivacy,
                onTap: () => _open(context, _privacyUrl),
              ),
              _Tile(
                icon: Icons.description_rounded,
                color: const Color(0xFF8B5CF6),
                title: l.profileTerms,
                onTap: () => _open(context, _termsUrl),
              ),
              _Tile(
                icon: Icons.info_rounded,
                color: AppColors.textSecondary,
                title: l.profileAbout,
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'RiseQuest',
                  applicationLegalese: l.profileTagline,
                ),
              ),
            ])),
            if (user != null) ...[
              const SizedBox(height: 20),
              r(_Group(title: l.profileAccount, children: [
                _Tile(
                  icon: Icons.logout_rounded,
                  color: AppColors.orange,
                  title: l.profileSignOut,
                  onTap: () => _signOut(context),
                ),
                _Tile(
                  icon: Icons.delete_forever_rounded,
                  color: _red,
                  title: l.profileDelete,
                  destructive: true,
                  onTap: () => _delete(context),
                ),
              ])),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------- Cards ----------------

class _SignedOutCard extends StatelessWidget {
  final VoidCallback onSignIn;
  final VoidCallback onRegister;
  const _SignedOutCard({required this.onSignIn, required this.onRegister});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF1B2B66)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_rounded,
                color: Colors.white, size: 30),
          ),
          const SizedBox(height: 14),
          Text(l.profileSignInTitle,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  letterSpacing: context.ls(-0.2),
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(l.profileSignInSub,
              style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onSignIn,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(l.authSignIn,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: onRegister,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: Colors.white38),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(l.authRegister,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final User user;
  final bool premium;
  const _AccountCard({required this.user, required this.premium});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : l.profileDefaultName;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.orange.withValues(alpha: 0.15),
              backgroundImage:
                  user.photoURL != null ? NetworkImage(user.photoURL!) : null,
              child: user.photoURL == null
                  ? Text(name[0].toUpperCase(),
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.orange))
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 20,
                          letterSpacing: context.ls(-0.2),
                          fontWeight: FontWeight.w800)),
                  if (user.email != null)
                    Text(user.email!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: (premium ? AppColors.gold : AppColors.border)
                          .withValues(alpha: premium ? 0.2 : 1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      premium ? l.profileBadgePremium : l.profileBadgeFree,
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: context.ls(0.6),
                        fontWeight: FontWeight.w800,
                        color: premium ? _amber : AppColors.textSecondary,
                      ),
                    ),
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

class _PremiumCard extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;
  const _PremiumCard({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [AppColors.gold, AppColors.orange],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.orange.withValues(alpha: 0.3),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.workspace_premium_rounded,
                  color: Colors.white, size: 36),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(active ? l.profilePremiumIsActive : l.profileUpgrade,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800)),
                    Text(active ? l.profileThanks : l.premiumBannerSub,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- Group / Tile / Theme ----------------

class _Group extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Group({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(title.toUpperCase(),
              style: TextStyle(
                  fontSize: 12,
                  letterSpacing: context.ls(1.1),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary)),
        ),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1)
                  const Divider(
                      height: 1, indent: 60, color: AppColors.border),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeSelector extends ConsumerWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mode = ref.watch(themeModeProvider);

    Widget seg(ThemeMode m, IconData icon, String label) {
      final on = mode == m;
      return Expanded(
        child: GestureDetector(
          onTap: () => setThemeMode(ref, m),
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: on ? AppColors.orange : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon,
                    size: 18,
                    color: on ? Colors.white : AppColors.textSecondary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color:
                              on ? Colors.white : AppColors.textSecondary)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          seg(ThemeMode.system, Icons.brightness_auto_rounded, l.themeSystem),
          seg(ThemeMode.light, Icons.light_mode_rounded, l.themeLight),
          seg(ThemeMode.dark, Icons.dark_mode_rounded, l.themeDark),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  const _Tile({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 19),
      ),
      title: Text(title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: destructive ? _red : null,
          )),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: trailing ??
          (onTap != null ? const Icon(Icons.chevron_right_rounded) : null),
    );
  }
}