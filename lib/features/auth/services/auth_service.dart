import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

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
      throw FirebaseAuthException(
        code: 'google-failed',
        message: 'Google sign-in failed. Check SHA keys and try again.',
      );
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

  /// User ko dikhane wala message. Khali string = cancel, kuch dikhana nahi.
  static String message(FirebaseAuthException e) {
    switch (e.code) {
      case 'canceled':
      case 'web-context-canceled':
      case 'popup-closed-by-user':
        return '';
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'email-already-in-use':
        return 'This email is already registered. Try signing in.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'requires-recent-login':
        return 'For security, please sign in again and retry.';
        case 'user-disabled':
        return 'This account has been disabled.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled yet.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email. Try another sign-in method.';
      case 'google-failed':
        return 'Google sign-in failed. Please try again.';
      default:
        return e.message ?? 'Something went wrong. Try again.';
    }
  }
}