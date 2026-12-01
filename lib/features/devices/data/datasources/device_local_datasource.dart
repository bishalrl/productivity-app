import 'package:mydays/core/constants/app_constants.dart';
import 'package:mydays/core/errors/exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

abstract class DeviceLocalDataSource {
  Future<String> getOrCreateDeviceId();
  Future<DateTime?> getLastActiveWriteAt();
  Future<void> setLastActiveWriteAt(DateTime time);
}

class DeviceLocalDataSourceImpl implements DeviceLocalDataSource {
  DeviceLocalDataSourceImpl({
    required SharedPreferences prefs,
    Uuid? uuid,
  })  : _prefs = prefs,
        _uuid = uuid ?? const Uuid();

  final SharedPreferences _prefs;
  final Uuid _uuid;

  @override
  Future<String> getOrCreateDeviceId() async {
    try {
      final existing = _prefs.getString(AppConstants.prefsDeviceIdKey);
      if (existing != null && existing.isNotEmpty) return existing;

      final id = _uuid.v4();
      await _prefs.setString(AppConstants.prefsDeviceIdKey, id);
      return id;
    } catch (e) {
      throw CacheException('Failed to persist device id: $e');
    }
  }

  @override
  Future<DateTime?> getLastActiveWriteAt() async {
    final ms = _prefs.getInt(AppConstants.prefsLastActiveWriteKey);
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  @override
  Future<void> setLastActiveWriteAt(DateTime time) async {
    await _prefs.setInt(
      AppConstants.prefsLastActiveWriteKey,
      time.toUtc().millisecondsSinceEpoch,
    );
  }
}
