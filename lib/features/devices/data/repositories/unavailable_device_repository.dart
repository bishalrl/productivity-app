import 'package:mydays/core/result/result.dart';
import 'package:mydays/core/utils/device_info_helper.dart';
import 'package:mydays/features/devices/data/datasources/device_local_datasource.dart';
import 'package:mydays/features/devices/domain/entities/device.dart';
import 'package:mydays/features/devices/domain/repositories/device_repository.dart';

/// Local-only device repo used when Firebase is unavailable so the UI can open.
class UnavailableDeviceRepository implements DeviceRepository {
  UnavailableDeviceRepository({
    required DeviceLocalDataSource local,
    required DeviceInfoHelper deviceInfoHelper,
    this.message =
        'Firebase is not configured. Device sync is unavailable until setup.',
  })  : _local = local,
        _deviceInfoHelper = deviceInfoHelper;

  final DeviceLocalDataSource _local;
  final DeviceInfoHelper _deviceInfoHelper;
  final String message;

  Device? _cached;

  @override
  Future<String> getOrCreateLocalDeviceId() => _local.getOrCreateDeviceId();

  @override
  Future<Result<Device>> registerOrUpdateCurrentDevice({
    required String userId,
  }) async {
    final deviceId = await _local.getOrCreateDeviceId();
    final info = await _deviceInfoHelper.load();
    final now = DateTime.now().toUtc();
    _cached = Device(
      id: deviceId,
      name: info.name,
      platform: info.platform,
      model: info.model,
      lastActiveAt: now,
      lastHeartbeatAt: now,
      notificationPermissionStatus: 'unknown',
      isInstalled: true,
      notificationPreferences: const {},
      activityStatus: 'local-only',
    );
    return Success(_cached!);
  }

  @override
  Future<Result<void>> touchLastActive({
    required String userId,
    bool force = false,
  }) async {
    return const Success(null);
  }

  @override
  Future<Result<Device?>> getCurrentDevice({required String userId}) async {
    return Success(_cached);
  }

  @override
  Stream<List<Device>> watchDevices({required String userId}) {
    return Stream.value(_cached == null ? const <Device>[] : <Device>[_cached!]);
  }
}
