import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../core/widgets/language_picker.dart';
import '../services/auth_service.dart';

enum _Mode { signIn, register, forgot }

const _red = Color(0xFFDC2626);
const _green = Color(0xFF16A34A);
final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

class AuthScreen extends StatefulWidget {
  final bool startOnRegister;
  const AuthScreen({super.key, this.startOnRegister = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _fName = FocusNode();
  final _fEmail = FocusNode();
  final _fPass = FocusNode();
  final _fConfirm = FocusNode();

  late final AnimationController _shake = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 450));
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200))
    ..repeat(reverse: true);

  late _Mode _mode;
  AutovalidateMode _auto = AutovalidateMode.disabled;
  bool _busy = false;
  bool _googleBusy = false;
  bool _hide = true;
  bool _sent = false; // reset link ja chuka hai
  String? _error;
  String? _errorCode;
  int _cooldown = 0;
  Timer? _timer;

  bool get _working => _busy || _googleBusy;

  AppL10n get _l => AppL10n.of(context);

  @override
  void initState() {
    super.initState();
    _mode = widget.startOnRegister ? _Mode.register : _Mode.signIn;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shake.dispose();
    _pulse.dispose();
    for (final c in [_name, _email, _pass, _confirm]) {
      c.dispose();
    }
    for (final f in [_fName, _fEmail, _fPass, _fConfirm]) {
      f.dispose();
    }
    super.dispose();
  }

  // ---------------- Helpers ----------------

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _setMode(_Mode m) {
    if (_working || m == _mode) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    setState(() {
      _mode = m;
      _sent = false;
      _error = null;
      _errorCode = null;
      _auto = AutovalidateMode.disabled;
    });
  }

  void _fail() {
    HapticFeedback.heavyImpact();
    _shake.forward(from: 0);
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_cooldown <= 1) {
        t.cancel();
        setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  void _finish() {
    TextInput.finishAutofillContext();
    if (mounted) Navigator.of(context).pop(true);
  }

  void _showError(FirebaseAuthException e) {
    final m = AuthService.message(e, _l);
    if (m.isEmpty) return; // user ne khud cancel kiya
    setState(() {
      _error = m;
      _errorCode = e.code;
    });
    _fail();
  }

  // ---------------- Actions ----------------

  Future<void> _submit() async {
    if (_working) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _errorCode = null;
      _auto = AutovalidateMode.onUserInteraction;
    });
    if (!(_formKey.currentState?.validate() ?? false)) {
      _fail();
      return;
    }

    setState(() => _busy = true);
    try {
      switch (_mode) {
        case _Mode.signIn:
          await AuthService.signInEmail(_email.text, _pass.text);
          _finish();
        case _Mode.register:
          await AuthService.register(_name.text, _email.text, _pass.text);
          _finish();
        case _Mode.forgot:
          await AuthService.resetPassword(_email.text);
          if (!mounted) return;
          HapticFeedback.mediumImpact();
          setState(() => _sent = true);
          _startCooldown();
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) _showError(e);
    } catch (_) {
      if (mounted) {
        setState(() => _error = _l.errorGeneric);
        _fail();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    if (_working) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _googleBusy = true;
      _error = null;
      _errorCode = null;
    });
    try {
      await AuthService.signInGoogle();
      _finish();
    } on FirebaseAuthException catch (e) {
      if (mounted) _showError(e);
    } catch (_) {
      if (mounted) {
        setState(() => _error = _l.errorGeneric);
        _fail();
      }
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  Future<void> _resend() async {
    if (_cooldown > 0 || _working) return;
    setState(() => _busy = true);
    try {
      await AuthService.resetPassword(_email.text);
      if (mounted) _snack(_l.authResetSentAgain);
      _startCooldown();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final m = AuthService.message(e, _l);
      if (m.isNotEmpty) _snack(m);
    } catch (_) {
      if (mounted) _snack(_l.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---------------- Validators ----------------

  String? _vName(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return _l.authEnterName;
    if (t.length < 2) return _l.authNameShort;
    return null;
  }

  String? _vEmail(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return _l.authEnterEmail;
    if (!_emailRe.hasMatch(t)) return _l.authInvalidEmail;
    return null;
  }

  String? _vPass(String? v) {
    final t = v ?? '';
    if (t.isEmpty) return _l.authEnterPassword;
    if (_mode == _Mode.register && t.length < 6) {
      return _l.authMin6;
    }
    return null;
  }

  String? _vConfirm(String? v) {
    if ((v ?? '').isEmpty) return _l.authConfirmYourPassword;
    if (v != _pass.text) return _l.authPasswordsMismatch;
    return null;
  }

  // ---------------- UI pieces ----------------

  InputDecoration _dec(String hint, IconData icon, {Widget? suffix}) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.textSecondary),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.card,
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.orange, 1.6),
      errorBorder: border(_red),
      focusedErrorBorder: border(_red, 1.6),
    );
  }

  Widget _eye() => IconButton(
        tooltip: _hide ? _l.authShowPassword : _l.authHidePassword,
        icon: Icon(_hide
            ? Icons.visibility_off_outlined
            : Icons.visibility_outlined),
        onPressed: () => setState(() => _hide = !_hide),
      );

  String get _title {
    if (_mode == _Mode.forgot) {
      return _sent ? _l.authCheckInbox : _l.authResetPassword;
    }
    return _mode == _Mode.register
        ? _l.authCreateYourAccount
        : _l.authWelcomeBack;
  }

  String get _subtitle {
    switch (_mode) {
      case _Mode.signIn:
        return _l.authSubSignIn;
      case _Mode.register:
        return _l.authSubRegister;
      case _Mode.forgot:
        return _sent
            ? _l.authSubSent(_email.text.trim())
            : _l.authSubForgot;
    }
  }

  IconData get _headerIcon {
    switch (_mode) {
      case _Mode.signIn:
        return Icons.alarm_on_rounded;
      case _Mode.register:
        return Icons.rocket_launch_rounded;
      case _Mode.forgot:
        return _sent ? Icons.mark_email_read_rounded : Icons.lock_reset_rounded;
    }
  }

  String get _cta {
    switch (_mode) {
      case _Mode.signIn:
        return _l.authSignIn;
      case _Mode.register:
        return _l.authCreateAccount;
      case _Mode.forgot:
        return _l.authSendResetLink;
    }
  }

  Widget _header() {
  return Column(
    children: [
      SizedBox(
        width: 92,
        height: 92,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Logo with pulsing glow
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, child) => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary
                          .withValues(alpha: 0.25 + 0.2 * _pulse.value),
                      blurRadius: 18 + 14 * _pulse.value,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: child,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 84,
                  height: 84,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Mode badge (changes with sign in / register / reset)
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.spark, AppColors.ember],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    width: 3,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  switchInCurve: Curves.easeOutBack,
                  transitionBuilder: (c, a) => ScaleTransition(
                    scale: a,
                    child: RotationTransition(
                      turns: Tween<double>(begin: -0.08, end: 0).animate(a),
                      child: FadeTransition(opacity: a, child: c),
                    ),
                  ),
                  child: Icon(_headerIcon,
                      key: ValueKey(_headerIcon),
                      color: AppColors.ink,
                      size: 18),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: Text(
          _title,
          key: ValueKey(_title),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
      ),
      const SizedBox(height: 6),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: Text(
          _subtitle,
          key: ValueKey(_subtitle),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ),
    ],
  );
}
  Widget _errorBanner() {
    return _Collapse(
      show: _error != null,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
          decoration: BoxDecoration(
            color: _red.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _red.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: _red, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(_error ?? '',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
              ),
              if (_errorCode == 'email-already-in-use')
                TextButton(
                  onPressed: () => _setMode(_Mode.signIn),
                  child: Text(_l.authSignIn),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form() {
    final l = _l;
    final register = _mode == _Mode.register;
    final forgot = _mode == _Mode.forgot;

    return AutofillGroup(
      child: Form(
        key: _formKey,
        autovalidateMode: _auto,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _errorBanner(),
            _Collapse(
              show: register,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _name,
                  focusNode: _fName,
                  enabled: !_working,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  inputFormatters: [LengthLimitingTextInputFormatter(40)],
                  decoration:
                      _dec(l.authFullName, Icons.person_outline_rounded),
                  validator: _vName,
                  onFieldSubmitted: (_) => _fEmail.requestFocus(),
                ),
              ),
            ),
            TextFormField(
              key: ValueKey('email-${_mode.name}'),
              controller: _email,
              focusNode: _fEmail,
              enabled: !_working,
              keyboardType: TextInputType.emailAddress,
              textInputAction:
                  forgot ? TextInputAction.done : TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'\s')),
                LengthLimitingTextInputFormatter(100),
              ],
              decoration: _dec(l.authEmail, Icons.mail_outline_rounded),
              validator: _vEmail,
              onFieldSubmitted: (_) =>
                  forgot ? _submit() : _fPass.requestFocus(),
            ),
            _Collapse(
              show: !forgot,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextFormField(
                  key: ValueKey('pass-${_mode.name}'),
                  controller: _pass,
                  focusNode: _fPass,
                  enabled: !_working,
                  obscureText: _hide,
                  textInputAction:
                      register ? TextInputAction.next : TextInputAction.done,
                  autofillHints: [
                    register
                        ? AutofillHints.newPassword
                        : AutofillHints.password
                  ],
                  inputFormatters: [LengthLimitingTextInputFormatter(64)],
                  decoration: _dec(l.authPassword, Icons.lock_outline_rounded,
                      suffix: _eye()),
                  validator: _vPass,
                  onFieldSubmitted: (_) =>
                      register ? _fConfirm.requestFocus() : _submit(),
                ),
              ),
            ),
            _Collapse(
              show: register,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _pass,
                  builder: (_, v, __) => _StrengthMeter(password: v.text),
                ),
              ),
            ),
            _Collapse(
              show: register,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextFormField(
                  controller: _confirm,
                  focusNode: _fConfirm,
                  enabled: !_working,
                  obscureText: _hide,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  inputFormatters: [LengthLimitingTextInputFormatter(64)],
                  decoration: _dec(
                      l.authConfirmPassword, Icons.verified_user_outlined),
                  validator: _vConfirm,
                  onFieldSubmitted: (_) => _submit(),
                ),
              ),
            ),
            // Forgot password link (sirf Sign in par)
            _Collapse(
              show: _mode == _Mode.signIn,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _working ? null : () => _setMode(_Mode.forgot),
                  child: Text(l.authForgotPassword),
                ),
              ),
            ),
            SizedBox(height: _mode == _Mode.signIn ? 4 : 18),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _working ? null : _submit,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white),
                      )
                    : AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(_cta,
                            key: ValueKey(_cta),
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
              ),
            ),
            // Google (Forgot mein nahi)
            _Collapse(
              show: !forgot,
              child: Column(
                children: [
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(child: Divider(color: AppColors.border)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(l.authOr,
                            style: const TextStyle(
                                color: AppColors.textSecondary)),
                      ),
                      const Expanded(child: Divider(color: AppColors.border)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed: _working ? null : _google,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: _googleBusy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.4),
                            )
                          : Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF4285F4)),
                              child: const Text('G',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14)),
                            ),
                      label: Text(l.authContinueGoogle,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l.authTerms,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            // Forgot mode: wapas Sign in
            _Collapse(
              show: forgot,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextButton.icon(
                  onPressed: _working ? null : () => _setMode(_Mode.signIn),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: Text(l.authBackToSignIn),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sentView() {
    final l = _l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.6, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (_, s, child) => Transform.scale(scale: s, child: child),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _green.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _green.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: _green),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.authSentInfo,
                    style: const TextStyle(fontSize: 13, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 54,
          child: FilledButton(
            onPressed: () => _setMode(_Mode.signIn),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(l.authBackToSignIn,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: (_cooldown > 0 || _working) ? null : _resend,
          child: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(_cooldown > 0
                  ? l.authResendIn(_cooldown)
                  : l.authResend),
        ),
        TextButton(
          onPressed: _working
              ? null
              : () {
                  _timer?.cancel();
                  setState(() {
                    _sent = false;
                    _cooldown = 0;
                  });
                },
          child: Text(l.authUseDifferentEmail),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final forgot = _mode == _Mode.forgot;

    return PopScope(
      canPop: !forgot && !_working,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && forgot && !_working) _setMode(_Mode.signIn);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  forgot ? Icons.arrow_back_rounded : Icons.close_rounded,
                  key: ValueKey(forgot),
                ),
              ),
              onPressed: _working
                  ? null
                  : () => forgot
                      ? _setMode(_Mode.signIn)
                      : Navigator.of(context).pop(),
            ),
            actions: const [LanguageButton()],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (_, v, child) => Opacity(
                  opacity: v,
                  child: Transform.translate(
                      offset: Offset(0, 18 * (1 - v)), child: child),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(),
                    const SizedBox(height: 24),
                    _Collapse(
                      show: !forgot,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: _ModeToggle(
                          register: _mode == _Mode.register,
                          signInLabel: l.authSignIn,
                          registerLabel: l.authRegister,
                          onChanged: (v) =>
                              _setMode(v ? _Mode.register : _Mode.signIn),
                        ),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _shake,
                      builder: (_, child) {
                        final t = _shake.value;
                        final dx = math.sin(t * math.pi * 5) * 10 * (1 - t);
                        return Transform.translate(
                            offset: Offset(dx, 0), child: child);
                      },
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeOutCubic,
                        transitionBuilder: (c, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween<Offset>(
                                    begin: const Offset(0, 0.05),
                                    end: Offset.zero)
                                .animate(a),
                            child: c,
                          ),
                        ),
                        child: (forgot && _sent)
                            ? KeyedSubtree(
                                key: const ValueKey('sent'),
                                child: _sentView())
                            : KeyedSubtree(
                                key: const ValueKey('form'), child: _form()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Small widgets ----------------

/// Show/hide with smooth height + fade.
class _Collapse extends StatelessWidget {
  final bool show;
  final Widget child;
  const _Collapse({required this.show, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
        child: show
            ? KeyedSubtree(key: const ValueKey('on'), child: child)
            : const SizedBox(key: ValueKey('off'), width: double.infinity),
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  final bool register;
  final String signInLabel;
  final String registerLabel;
  final ValueChanged<bool> onChanged;
  const _ModeToggle({
    required this.register,
    required this.signInLabel,
    required this.registerLabel,
    required this.onChanged,
  });

  Widget _seg(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: register
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _seg(signInLabel, !register, () => onChanged(false)),
              _seg(registerLabel, register, () => onChanged(true)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StrengthMeter extends StatelessWidget {
  final String password;
  const _StrengthMeter({required this.password});

  /// 0 = khali, 1 = weak, 2 = fair, 3 = good, 4 = strong
  int get _level {
    final p = password;
    if (p.isEmpty) return 0;
    if (p.length < 6) return 1;
    var s = 0;
    if (p.length >= 10) s++;
    if (RegExp(r'[a-z]').hasMatch(p) && RegExp(r'[A-Z]').hasMatch(p)) s++;
    if (RegExp(r'\d').hasMatch(p)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) s++;
    return (s + 1).clamp(1, 4);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final level = _level;
    final labels = ['', l.strengthTooWeak, l.strengthFair, l.strengthGood, l.strengthStrong];
    final colors = [
      AppColors.border,
      _red,
      AppColors.orange,
      const Color(0xFF84CC16),
      _green,
    ];
    final color = colors[level];

    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              for (var i = 1; i <= 4; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 5,
                    margin: EdgeInsetsDirectional.only(end: i == 4 ? 0 : 5),
                    decoration: BoxDecoration(
                      color: i <= level ? color : AppColors.border,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 76,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              level == 0 ? l.strengthMin6 : labels[level],
              key: ValueKey(level),
              textAlign: TextAlign.end,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: level == 0 ? AppColors.textSecondary : color),
            ),
          ),
        ),
      ],
    );
  }
}