import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mydays/features/devices/domain/entities/device.dart';

class DeviceModel extends Device {
  const DeviceModel({
    required super.id,
    required super.name,
    required super.platform,
    required super.lastActiveAt,
    required super.lastHeartbeatAt,
    required super.notificationPermissionStatus,
    required super.isInstalled,
    required super.notificationPreferences,
    required super.activityStatus,
    super.fcmToken,
    super.model,
  });

  factory DeviceModel.fromEntity(Device device) {
    return DeviceModel(
      id: device.id,
      name: device.name,
      platform: device.platform,
      lastActiveAt: device.lastActiveAt,
      lastHeartbeatAt: device.lastHeartbeatAt,
      notificationPermissionStatus: device.notificationPermissionStatus,
      isInstalled: device.isInstalled,
      notificationPreferences: device.notificationPreferences,
      activityStatus: device.activityStatus,
      fcmToken: device.fcmToken,
      model: device.model,
    );
  }

  factory DeviceModel.fromFirestore(String id, Map<String, dynamic> data) {
    return DeviceModel(
      id: id,
      name: data['name'] as String? ?? 'Unknown device',
      platform: data['platform'] as String? ?? 'unknown',
      lastActiveAt: _parseDate(data['lastActiveAt']) ?? DateTime.now().toUtc(),
      lastHeartbeatAt:
          _parseDate(data['lastHeartbeatAt']) ?? DateTime.now().toUtc(),
      notificationPermissionStatus:
          data['notificationPermissionStatus'] as String? ?? 'unknown',
      isInstalled: data['isInstalled'] as bool? ?? true,
      notificationPreferences: Map<String, dynamic>.from(
        data['notificationPreferences'] as Map? ?? const {},
      ),
      activityStatus: data['activityStatus'] as String? ?? 'unknown',
      fcmToken: data['fcmToken'] as String?,
      model: data['model'] as String?,
    );
  }

  Map<String, dynamic> toFirestore({bool mergeTimestamps = true}) {
    return {
      'name': name,
      'platform': platform,
      'lastActiveAt': Timestamp.fromDate(lastActiveAt.toUtc()),
      'lastHeartbeatAt': Timestamp.fromDate(lastHeartbeatAt.toUtc()),
      'notificationPermissionStatus': notificationPermissionStatus,
      'isInstalled': isInstalled,
      'notificationPreferences': notificationPreferences,
      'activityStatus': activityStatus,
      'fcmToken': fcmToken,
      'model': model,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    if (value is String) return DateTime.tryParse(value)?.toUtc();
    return null;
  }
}
