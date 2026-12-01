import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:mydays/firebase_options.dart';

class FirebaseInitResult {
  const FirebaseInitResult({
    required this.isAvailable,
    this.errorMessage,
  });

  final bool isAvailable;
  final String? errorMessage;

  static const unavailable = FirebaseInitResult(
    isAvailable: false,
    errorMessage:
        'Firebase is not configured. Run `flutterfire configure` and replace '
        'lib/firebase_options.dart, then rebuild.',
  );
}

/// Initializes Firebase when options look real. Never throws — returns status.
Future<FirebaseInitResult> initializeFirebaseSafely() async {
  if (!DefaultFirebaseOptions.isConfigured) {
    debugPrint(
      'LifeOS: skipping Firebase.initializeApp — placeholder options detected.',
    );
    return FirebaseInitResult.unavailable;
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return const FirebaseInitResult(isAvailable: true);
  } catch (e, st) {
    debugPrint('LifeOS: Firebase.initializeApp failed: $e\n$st');
    return FirebaseInitResult(
      isAvailable: false,
      errorMessage: 'Firebase failed to start: $e',
    );
  }
}
