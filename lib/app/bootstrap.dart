import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mydays/app/app.dart';
import 'package:mydays/core/firebase/firebase_init.dart';
import 'package:mydays/core/providers/core_providers.dart';
import 'package:mydays/features/auth/data/repositories/unavailable_auth_repository.dart';
import 'package:mydays/features/devices/data/datasources/device_local_datasource.dart';
import 'package:mydays/features/devices/data/repositories/unavailable_device_repository.dart';
import 'package:mydays/core/utils/device_info_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final prefs = await SharedPreferences.getInstance();
  final firebase = await initializeFirebaseSafely();

  if (firebase.isAvailable && !kIsWeb) {
    // Offline-first cache for Firestore (schedules in later phases).
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  final overrides = <Override>[
    sharedPreferencesProvider.overrideWithValue(prefs),
    firebaseAvailableProvider.overrideWithValue(firebase.isAvailable),
    firebaseStatusMessageProvider.overrideWithValue(firebase.errorMessage),
  ];

  if (!firebase.isAvailable) {
    final local = DeviceLocalDataSourceImpl(prefs: prefs);
    overrides.addAll([
      authRepositoryProvider.overrideWithValue(
        UnavailableAuthRepository(
          firebase.errorMessage ?? FirebaseInitResult.unavailable.errorMessage!,
        ),
      ),
      deviceRepositoryProvider.overrideWithValue(
        UnavailableDeviceRepository(
          local: local,
          deviceInfoHelper: DeviceInfoHelper(),
          message:
              firebase.errorMessage ?? FirebaseInitResult.unavailable.errorMessage!,
        ),
      ),
    ]);
  }

  runApp(
    ProviderScope(
      overrides: overrides,
      child: const LifeOsApp(),
    ),
  );
}
