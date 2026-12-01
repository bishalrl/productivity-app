import 'package:mydays/core/result/result.dart';
import 'package:mydays/features/devices/domain/entities/device.dart';

abstract class DeviceRepository {
  Future<String> getOrCreateLocalDeviceId();

  Future<Result<Device>> registerOrUpdateCurrentDevice({
    required String userId,
  });

  Future<Result<void>> touchLastActive({
    required String userId,
    bool force = false,
  });

  Future<Result<Device?>> getCurrentDevice({required String userId});

  Stream<List<Device>> watchDevices({required String userId});
}
