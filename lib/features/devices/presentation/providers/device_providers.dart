import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mydays/core/providers/core_providers.dart';
import 'package:mydays/features/auth/presentation/providers/auth_providers.dart';
import 'package:mydays/features/devices/domain/entities/device.dart';

final currentDeviceProvider = FutureProvider<Device?>((ref) async {
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return null;

  final repository = ref.watch(deviceRepositoryProvider);
  final registerResult =
      await repository.registerOrUpdateCurrentDevice(userId: user.id);
  if (registerResult.isFailure) {
    throw Exception(registerResult.errorOrNull);
  }

  return registerResult.valueOrNull;
});

final registeredDevicesProvider = StreamProvider<List<Device>>((ref) {
  final auth = ref.watch(authStateProvider);
  return auth.when(
    data: (user) {
      if (user == null) return Stream.value(const <Device>[]);
      return ref.watch(deviceRepositoryProvider).watchDevices(userId: user.id);
    },
    loading: () => Stream.value(const <Device>[]),
    error: (_, _) => Stream.value(const <Device>[]),
  );
});

/// Registers device and touches lastActive when auth becomes available.
final deviceSessionBootstrapProvider = Provider<void>((ref) {
  ref.listen<AsyncValue<dynamic>>(authStateProvider, (previous, next) {
    next.whenData((user) async {
      if (user == null) return;
      final repository = ref.read(deviceRepositoryProvider);
      await repository.registerOrUpdateCurrentDevice(userId: user.id);
    });
  });
});
