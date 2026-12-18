import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_info.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../core/widgets/language_picker.dart';
import '../../../data/database/database_provider.dart';
import '../../auth/screens/auth_screen.dart';
import '../../auth/services/auth_service.dart';
import '../../dashboard/widgets/dashboard_widgets.dart' show Reveal;
import '../../premium/premium_providers.dart';
import '../../premium/premium_screen.dart';

// TODO: put your real links here
const _privacyUrl = 'https://example.com/privacy';
const _termsUrl = 'https://example.com/terms';

const _red = AppColors.danger;
const _amber = Color(0xFF9A5B00);

// ---------------- Helpers ----------------

/// Slide + fade page transition instead of the default jump.
void _push(BuildContext c, Widget w) {
  HapticFeedback.selectionClick();
  Navigator.of(c).push(PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, __, ___) => w,
    transitionsBuilder: (_, a, __, child) {
      final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
                  begin: const Offset(0, 0.06), end: Offset.zero)
              .animate(curved),
          child: child,
        ),
      );
    },
  ));
}

void _snack(BuildContext c, String t) => ScaffoldMessenger.of(c)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(
    content: Text(t),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  ));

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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _red),
          onPressed: () => Navigator.pop(d, true),
          child: Text(action),
        ),
      ],
    ),
  );
}

// ---------------- Screen ----------------

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final l = context.l10n;
    final ok = await _confirm(context,
        title: l.profileSignOutTitle,
        body: l.profileSignOutBody,
        action: l.profileSignOut);
    if (ok == true) {
      HapticFeedback.mediumImpact();
      await AuthService.signOut();
    }
  }

  Future<void> _delete(BuildContext context) async {
    final l = context.l10n;
    HapticFeedback.heavyImpact();
    final ok = await _confirm(context,
        title: l.profileDeleteTitle,
        body: l.profileDeleteBody,
        action: l.profileDelete);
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

  Future<void> _editName(
      BuildContext context, WidgetRef ref, User user) async {
    final l = context.l10n;
    final ctrl = TextEditingController(text: user.displayName ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(l.authFullName),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (v) => Navigator.pop(d, v.trim()),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.person_outline_rounded),
            filled: true,
            fillColor: AppColors.card,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d), child: Text(l.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(d, ctrl.text.trim()),
            child: const Icon(Icons.check_rounded),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (name == null || name.length < 2 || name == user.displayName) return;
    try {
      await user.updateDisplayName(name);
      await user.reload();
      ref.invalidate(authStateProvider);
      HapticFeedback.mediumImpact();
    } catch (_) {
      if (context.mounted) _snack(context, context.l10n.errorGeneric);
    }
  }

  Future<void> _open(BuildContext context, String url) async {
    final ok =
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) _snack(context, context.l10n.profileLinkError);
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

    void toggleSound(bool v) {
      HapticFeedback.selectionClick();
      ref.read(databaseProvider).setSetting('typing_sound', v ? '1' : '0');
    }

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverAppBar.large(
            surfaceTintColor: Colors.transparent,
            title: Text(l.profileTitle,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            actions: const [LanguageButton(), SizedBox(width: 6)],
          ),
          SliverSafeArea(
            top: false,
            sliver: SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 48),
              sliver: SliverList.list(children: [
                r(user == null
                    ? _SignedOutCard(
                        onSignIn: () => _push(context, const AuthScreen()),
                        onRegister: () => _push(context,
                            const AuthScreen(startOnRegister: true)),
                      )
                    : _AccountCard(
                        user: user,
                        premium: premium,
                        onEdit: () => _editName(context, ref, user),
                      )),
                const SizedBox(height: 16),
                r(_PremiumCard(
                  active: premium,
                  onTap: () => _push(context, const PremiumScreen()),
                )),
                const SizedBox(height: 28),
                r(_Group(
                  title: l.profileAppearance,
                  children: const [_ThemeSelector()],
                )),
                const SizedBox(height: 22),
                r(_Group(title: l.profilePreferences, children: [
                  _Tile(
                    icon: Icons.keyboard_rounded,
                    color: AppColors.primary,
                    title: l.profileTypingSound,
                    trailing: Switch(value: typingSound, onChanged: toggleSound),
                    onTap: () => toggleSound(!typingSound),
                  ),
                  _Tile(
                    icon: Icons.notifications_active_rounded,
                    color: AppColors.ember,
                    title: l.profileNotifications,
                    subtitle: l.profileNotificationsSub,
                    onTap: openAppSettings,
                  ),
                ])),
                const SizedBox(height: 22),
                r(_Group(title: l.profileSubscription, children: [
                  _Tile(
                    icon: Icons.workspace_premium_rounded,
                    color: AppColors.spark,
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
                const SizedBox(height: 22),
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
                      applicationName: kAppName,
                      applicationIcon: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset('assets/images/logo.png',
                            width: 52, height: 52),
                      ),
                      applicationLegalese: l.profileTagline,
                    ),
                  ),
                ])),
                if (user != null) ...[
                  const SizedBox(height: 22),
                  r(_Group(title: l.profileAccount, children: [
                    _Tile(
                      icon: Icons.logout_rounded,
                      color: AppColors.ember,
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
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- Press-scale wrapper ----------------

class _Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius radius;
  const _Pressable(
      {required this.child, this.onTap, required this.radius});

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _down ? 0.97 : 1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: Listener(
        onPointerDown: (_) => setState(() => _down = true),
        onPointerUp: (_) => setState(() => _down = false),
        onPointerCancel: (_) => setState(() => _down = false),
        child: Material(
          color: Colors.transparent,
          borderRadius: widget.radius,
          child: InkWell(
              borderRadius: widget.radius,
              onTap: widget.onTap,
              child: widget.child),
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
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset('assets/images/logo.png',
                width: 56, height: 56),
          ),
          const SizedBox(height: 16),
          Text(l.profileSignInTitle,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  letterSpacing: context.ls(-0.2),
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(l.profileSignInSub,
              style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onSignIn,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.spark,
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(l.authSignIn,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: onRegister,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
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
  final VoidCallback onEdit;
  const _AccountCard(
      {required this.user, required this.premium, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : l.profileDefaultName;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Hero(
            tag: 'profile-avatar',
            child: CircleAvatar(
              radius: 33,
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              backgroundImage:
                  user.photoURL != null ? NetworkImage(user.photoURL!) : null,
              child: user.photoURL == null
                  ? Text(name.characters.first.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary))
                  : null,
            ),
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
                      style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: premium
                        ? AppColors.spark.withValues(alpha: 0.22)
                        : AppColors.card,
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
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_rounded, size: 20),
            color: AppColors.textSecondary,
          ),
        ],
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
    final radius = BorderRadius.circular(22);
    return _Pressable(
      radius: radius,
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            colors: [AppColors.spark, AppColors.ember],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.ember.withValues(alpha: 0.30),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.workspace_premium_rounded,
                color: AppColors.ink, size: 36),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(active ? l.profilePremiumIsActive : l.profileUpgrade,
                      style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w800)),
                  Text(active ? l.profileThanks : l.premiumBannerSub,
                      style: TextStyle(
                          color: AppColors.ink.withValues(alpha: 0.75),
                          fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.ink),
          ],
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
          padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
          child: Text(title,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary)),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1)
                  const Divider(
                      height: 1, indent: 64, color: AppColors.border),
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
    final items = [
      (ThemeMode.system, Icons.brightness_auto_rounded, l.themeSystem),
      (ThemeMode.light, Icons.light_mode_rounded, l.themeLight),
      (ThemeMode.dark, Icons.dark_mode_rounded, l.themeDark),
    ];
    final index = items.indexWhere((e) => e.$1 == mode);

    return Padding(
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        height: 46,
        child: Stack(
          children: [
            // Sliding pill
            AnimatedAlign(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              alignment: Alignment(-1 + index * 1.0, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / 3,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (final e in items)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setThemeMode(ref, e.$1);
                      },
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(e.$2,
                                size: 18,
                                color: mode == e.$1
                                    ? Colors.white
                                    : AppColors.textSecondary),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(e.$3,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: mode == e.$1
                                          ? Colors.white
                                          : AppColors.textSecondary)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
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
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap!();
            },
      contentPadding:
          const EdgeInsetsDirectional.only(start: 16, end: 12),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: color, size: 20),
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