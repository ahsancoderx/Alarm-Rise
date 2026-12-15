import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../l10n/app_localizations.dart';

final authStateProvider = StreamProvider<User?>(
  (ref) => FirebaseAuth.instance.userChanges(),
);

class AuthService {
  AuthService._();
  static final _auth = FirebaseAuth.instance;
  static bool _googleReady = false;

  static Future<void> signInEmail(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
        email: email.trim(), password: password);
  }

  static Future<void> register(
      String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    await cred.user?.updateDisplayName(name.trim());
    await cred.user?.reload();
  }

  static Future<void> signInGoogle() async {
    final google = GoogleSignIn.instance;
    if (!_googleReady) {
      await google.initialize(
        serverClientId: dotenv.env['GOOGLE_WEB_CLIENT_ID'],
      );
      _googleReady = true;
    }
    try {
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw FirebaseAuthException(code: 'invalid-credential');
      }
      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw FirebaseAuthException(code: 'canceled'); // user ne khud band kiya
      }
      throw FirebaseAuthException(code: 'google-failed');
    }
  }

  static Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  static Future<void> signOut() async {
    if (_googleReady) await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  static Future<void> deleteAccount() async {
    await _auth.currentUser?.delete();
  }

  /// User ko dikhane wala message (user ki language mein).
  /// Khali string = cancel, kuch dikhana nahi.
  static String message(FirebaseAuthException e, AppL10n l) {
    switch (e.code) {
      case 'canceled':
      case 'web-context-canceled':
      case 'popup-closed-by-user':
        return '';
      case 'invalid-email':
        return l.errInvalidEmail;
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return l.errWrongCredentials;
      case 'email-already-in-use':
        return l.errEmailInUse;
      case 'weak-password':
        return l.errWeakPassword;
      case 'network-request-failed':
        return l.errNoInternet;
      case 'too-many-requests':
        return l.errTooManyAttempts;
      case 'requires-recent-login':
        return l.errRecentLogin;
      case 'user-disabled':
        return l.errUserDisabled;
      case 'operation-not-allowed':
        return l.errOpNotAllowed;
      case 'account-exists-with-different-credential':
        return l.errDifferentCredential;
      case 'google-failed':
        return l.errGoogleFailed;
      default:
        return l.errorGeneric;
    }
  }
}