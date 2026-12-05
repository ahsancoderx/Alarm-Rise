
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Firebase is not configured for this platform.',
        );
    }
  }

  static FirebaseOptions get web => FirebaseOptions(
        apiKey: dotenv.env['FIREBASE_WEB_API_KEY']!,
        appId: '1:918310930578:web:c764a3095c74cb208fbe4b',
        messagingSenderId: '918310930578',
        projectId: 'dayspark-4bd3c',
        authDomain: 'dayspark-4bd3c.firebaseapp.com',
        storageBucket: 'dayspark-4bd3c.firebasestorage.app',
        measurementId: 'G-NDZ5R9LCXB',
      );

  static FirebaseOptions get android => FirebaseOptions(
        apiKey: dotenv.env['FIREBASE_ANDROID_API_KEY']!,
        appId: '1:918310930578:android:0ceea76f5a6c7b6a8fbe4b',
        messagingSenderId: '918310930578',
        projectId: 'dayspark-4bd3c',
        storageBucket: 'dayspark-4bd3c.firebasestorage.app',
      );
}
