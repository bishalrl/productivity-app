import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mydays/core/utils/device_info_helper.dart';
import 'package:mydays/features/devices/data/datasources/device_local_datasource.dart';
import 'package:mydays/features/devices/data/datasources/device_remote_datasource.dart';
import 'package:mydays/features/devices/data/models/device_model.dart';
import 'package:mydays/features/devices/data/repositories/device_repository_impl.dart';

class _MockRemote extends Mock implements DeviceRemoteDataSource {}

class _MockLocal extends Mock implements DeviceLocalDataSource {}

class _MockInfo extends Mock implements DeviceInfoHelper {}

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late _MockInfo info;
  late DeviceRepositoryImpl repository;
  final fixedNow = DateTime.utc(2026, 12, 1, 8, 0);

  setUpAll(() {
    registerFallbackValue(
      DeviceModel(
        id: 'id',
        name: 'n',
        platform: 'android',
        lastActiveAt: fixedNow,
        lastHeartbeatAt: fixedNow,
        notificationPermissionStatus: 'unknown',
        isInstalled: true,
        notificationPreferences: const {},
        activityStatus: 'active',
      ),
    );
  });

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    info = _MockInfo();
    repository = DeviceRepositoryImpl(
      remote: remote,
      local: local,
      deviceInfoHelper: info,
      clock: () => fixedNow,
    );
  });

  test('registerOrUpdateCurrentDevice upserts device and stores throttle stamp',
      () async {
    when(() => local.getOrCreateDeviceId()).thenAnswer((_) async => 'device-1');
    when(() => info.load()).thenAnswer(
      (_) async => const DevicePlatformInfo(
        platform: 'macos',
        name: 'Bishal MacBook',
        model: 'MacBookPro',
      ),
    );
    when(() => remote.upsertDevice(userId: any(named: 'userId'), device: any(named: 'device')))
        .thenAnswer((_) async {});
    when(() => local.setLastActiveWriteAt(any())).thenAnswer((_) async {});

    final result =
        await repository.registerOrUpdateCurrentDevice(userId: 'user-1');

    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull?.id, 'device-1');
    expect(result.valueOrNull?.platform, 'macos');
    verify(() => local.setLastActiveWriteAt(fixedNow)).called(1);
  });

  test('touchLastActive skips remote write when throttled', () async {
    when(() => local.getLastActiveWriteAt())
        .thenAnswer((_) async => fixedNow.subtract(const Duration(minutes: 1)));

    final result = await repository.touchLastActive(userId: 'user-1');

    expect(result.isSuccess, isTrue);
    verifyNever(
      () => remote.updateActivityTimestamps(
        userId: any(named: 'userId'),
        deviceId: any(named: 'deviceId'),
        lastActiveAt: any(named: 'lastActiveAt'),
        lastHeartbeatAt: any(named: 'lastHeartbeatAt'),
        activityStatus: any(named: 'activityStatus'),
      ),
    );
  });

  test('touchLastActive writes when throttle expired', () async {
    when(() => local.getLastActiveWriteAt())
        .thenAnswer((_) async => fixedNow.subtract(const Duration(minutes: 6)));
    when(() => local.getOrCreateDeviceId()).thenAnswer((_) async => 'device-1');
    when(
      () => remote.updateActivityTimestamps(
        userId: any(named: 'userId'),
        deviceId: any(named: 'deviceId'),
        lastActiveAt: any(named: 'lastActiveAt'),
        lastHeartbeatAt: any(named: 'lastHeartbeatAt'),
        activityStatus: any(named: 'activityStatus'),
      ),
    ).thenAnswer((_) async {});
    when(() => local.setLastActiveWriteAt(any())).thenAnswer((_) async {});

    final result = await repository.touchLastActive(userId: 'user-1');

    expect(result.isSuccess, isTrue);
    verify(
      () => remote.updateActivityTimestamps(
        userId: 'user-1',
        deviceId: 'device-1',
        lastActiveAt: fixedNow,
        lastHeartbeatAt: fixedNow,
        activityStatus: 'active',
      ),
    ).called(1);
  });
}
