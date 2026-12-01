// Example FlutterFire options for open-source contributors.
//
// Setup:
//   1. cp lib/firebase_options.example.dart lib/firebase_options.dart
//   2. Prefer generating real values with:
//        dart pub global activate flutterfire_cli
//        flutterfire configure
//
// Do NOT commit your personal lib/firebase_options.dart (it is gitignored).
// Unit tests do not require a live Firebase project.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static bool get isConfigured {
    try {
      final options = currentPlatform;
      return options.apiKey != 'REPLACE_ME' &&
          options.projectId != 'lifeos-replace-me' &&
          !options.apiKey.startsWith('REPLACE');
    } catch (_) {
      return false;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:000000000000:web:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'lifeos-replace-me',
    authDomain: 'lifeos-replace-me.firebaseapp.com',
    storageBucket: 'lifeos-replace-me.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'lifeos-replace-me',
    storageBucket: 'lifeos-replace-me.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:000000000000:ios:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'lifeos-replace-me',
    storageBucket: 'lifeos-replace-me.appspot.com',
    iosBundleId: 'com.example.mydays',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:000000000000:ios:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'lifeos-replace-me',
    storageBucket: 'lifeos-replace-me.appspot.com',
    iosBundleId: 'com.example.mydays',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:000000000000:web:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'lifeos-replace-me',
    storageBucket: 'lifeos-replace-me.appspot.com',
  );
}
