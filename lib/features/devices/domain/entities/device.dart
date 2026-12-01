import 'package:equatable/equatable.dart';

class Device extends Equatable {
  const Device({
    required this.id,
    required this.name,
    required this.platform,
    required this.lastActiveAt,
    required this.lastHeartbeatAt,
    required this.notificationPermissionStatus,
    required this.isInstalled,
    required this.notificationPreferences,
    required this.activityStatus,
    this.fcmToken,
    this.model,
  });

  final String id;
  final String name;
  final String platform;
  final DateTime lastActiveAt;
  final DateTime lastHeartbeatAt;
  final String notificationPermissionStatus;
  final bool isInstalled;
  final Map<String, dynamic> notificationPreferences;
  final String activityStatus;
  final String? fcmToken;
  final String? model;

  Device copyWith({
    String? id,
    String? name,
    String? platform,
    DateTime? lastActiveAt,
    DateTime? lastHeartbeatAt,
    String? notificationPermissionStatus,
    bool? isInstalled,
    Map<String, dynamic>? notificationPreferences,
    String? activityStatus,
    String? fcmToken,
    String? model,
  }) {
    return Device(
      id: id ?? this.id,
      name: name ?? this.name,
      platform: platform ?? this.platform,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      lastHeartbeatAt: lastHeartbeatAt ?? this.lastHeartbeatAt,
      notificationPermissionStatus:
          notificationPermissionStatus ?? this.notificationPermissionStatus,
      isInstalled: isInstalled ?? this.isInstalled,
      notificationPreferences:
          notificationPreferences ?? this.notificationPreferences,
      activityStatus: activityStatus ?? this.activityStatus,
      fcmToken: fcmToken ?? this.fcmToken,
      model: model ?? this.model,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        platform,
        lastActiveAt,
        lastHeartbeatAt,
        notificationPermissionStatus,
        isInstalled,
        notificationPreferences,
        activityStatus,
        fcmToken,
        model,
      ];
}
