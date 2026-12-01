import 'package:mydays/core/constants/app_constants.dart';
import 'package:mydays/core/errors/exceptions.dart';
import 'package:mydays/core/result/result.dart';
import 'package:mydays/core/utils/device_info_helper.dart';
import 'package:mydays/core/utils/throttle.dart';
import 'package:mydays/features/devices/data/datasources/device_local_datasource.dart';
import 'package:mydays/features/devices/data/datasources/device_remote_datasource.dart';
import 'package:mydays/features/devices/data/models/device_model.dart';
import 'package:mydays/features/devices/domain/entities/device.dart';
import 'package:mydays/features/devices/domain/repositories/device_repository.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  DeviceRepositoryImpl({
    required DeviceRemoteDataSource remote,
    required DeviceLocalDataSource local,
    required DeviceInfoHelper deviceInfoHelper,
    DateTime Function()? clock,
  })  : _remote = remote,
        _local = local,
        _deviceInfoHelper = deviceInfoHelper,
        _clock = clock ?? DateTime.now;

  final DeviceRemoteDataSource _remote;
  final DeviceLocalDataSource _local;
  final DeviceInfoHelper _deviceInfoHelper;
  final DateTime Function() _clock;

  @override
  Future<String> getOrCreateLocalDeviceId() => _local.getOrCreateDeviceId();

  @override
  Future<Result<Device>> registerOrUpdateCurrentDevice({
    required String userId,
  }) async {
    try {
      final deviceId = await _local.getOrCreateDeviceId();
      final info = await _deviceInfoHelper.load();
      final now = _clock().toUtc();

      final device = DeviceModel(
        id: deviceId,
        name: info.name,
        platform: info.platform,
        model: info.model,
        lastActiveAt: now,
        lastHeartbeatAt: now,
        notificationPermissionStatus: 'unknown',
        isInstalled: true,
        notificationPreferences: const {
          'schedule': true,
          'hydration': true,
          'dailyReview': true,
        },
        activityStatus: 'active',
      );

      await _remote.upsertDevice(userId: userId, device: device);
      await _local.setLastActiveWriteAt(now);
      return Success(device);
    } on DeviceException catch (e) {
      return ResultFailure(e.message);
    } on CacheException catch (e) {
      return ResultFailure(e.message);
    } catch (e) {
      return ResultFailure('Device registration failed: $e');
    }
  }

  @override
  Future<Result<void>> touchLastActive({
    required String userId,
    bool force = false,
  }) async {
    try {
      final now = _clock().toUtc();
      final lastWrite = await _local.getLastActiveWriteAt();
      final allowed = force ||
          shouldAllowThrottledAction(
            lastAllowed: lastWrite,
            now: now,
            interval: AppConstants.activityThrottle,
          );
      if (!allowed) {
        return const Success(null);
      }

      final deviceId = await _local.getOrCreateDeviceId();
      await _remote.updateActivityTimestamps(
        userId: userId,
        deviceId: deviceId,
        lastActiveAt: now,
        lastHeartbeatAt: now,
        activityStatus: 'active',
      );
      await _local.setLastActiveWriteAt(now);
      return const Success(null);
    } on DeviceException catch (e) {
      return ResultFailure(e.message);
    } on CacheException catch (e) {
      return ResultFailure(e.message);
    } catch (e) {
      return ResultFailure('Failed to update last active: $e');
    }
  }

  @override
  Future<Result<Device?>> getCurrentDevice({required String userId}) async {
    try {
      final deviceId = await _local.getOrCreateDeviceId();
      final device =
          await _remote.getDevice(userId: userId, deviceId: deviceId);
      return Success(device);
    } on DeviceException catch (e) {
      return ResultFailure(e.message);
    } catch (e) {
      return ResultFailure('Failed to load current device: $e');
    }
  }

  @override
  Stream<List<Device>> watchDevices({required String userId}) {
    return _remote.watchDevices(userId: userId);
  }
}
