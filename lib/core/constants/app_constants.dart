class AppConstants {
  AppConstants._();

  static const String appName = 'LifeOS';
  static const String defaultTimezone = 'Asia/Kathmandu';

  /// Minimum interval between Firestore lastActive writes (cost control).
  static const Duration activityThrottle = Duration(minutes: 5);

  /// Minimum interval between heartbeat writes while foregrounded.
  static const Duration heartbeatInterval = Duration(minutes: 10);

  /// Default inactivity window for active-device selection (Phase 4).
  static const Duration activeDeviceThreshold = Duration(minutes: 15);

  static const String prefsDeviceIdKey = 'lifeos_device_id';
  static const String prefsLastActiveWriteKey = 'lifeos_last_active_write_ms';
}
