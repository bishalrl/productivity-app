import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mydays/core/utils/device_info_helper.dart';
import 'package:mydays/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mydays/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mydays/features/auth/domain/repositories/auth_repository.dart';
import 'package:mydays/features/devices/data/datasources/device_local_datasource.dart';
import 'package:mydays/features/devices/data/datasources/device_remote_datasource.dart';
import 'package:mydays/features/devices/data/repositories/device_repository_impl.dart';
import 'package:mydays/features/devices/domain/repositories/device_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// True only after a successful Firebase.initializeApp.
final firebaseAvailableProvider = Provider<bool>((ref) => false);

final firebaseStatusMessageProvider = Provider<String?>((ref) => null);

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    throw StateError('Firebase Auth accessed before Firebase was initialized.');
  }
  return FirebaseAuth.instance;
});

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    throw StateError('Firestore accessed before Firebase was initialized.');
  }
  return FirebaseFirestore.instance;
});

final deviceInfoHelperProvider = Provider<DeviceInfoHelper>((ref) {
  return DeviceInfoHelper();
});

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(
    auth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
});

final deviceLocalDataSourceProvider = Provider<DeviceLocalDataSource>((ref) {
  return DeviceLocalDataSourceImpl(prefs: ref.watch(sharedPreferencesProvider));
});

final deviceRemoteDataSourceProvider = Provider<DeviceRemoteDataSource>((ref) {
  return DeviceRemoteDataSourceImpl(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  return DeviceRepositoryImpl(
    remote: ref.watch(deviceRemoteDataSourceProvider),
    local: ref.watch(deviceLocalDataSourceProvider),
    deviceInfoHelper: ref.watch(deviceInfoHelperProvider),
  );
});
