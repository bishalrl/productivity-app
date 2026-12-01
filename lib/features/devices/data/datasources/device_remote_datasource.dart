import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mydays/core/errors/exceptions.dart';
import 'package:mydays/features/devices/data/models/device_model.dart';

abstract class DeviceRemoteDataSource {
  Future<void> upsertDevice({
    required String userId,
    required DeviceModel device,
  });

  Future<void> updateActivityTimestamps({
    required String userId,
    required String deviceId,
    required DateTime lastActiveAt,
    required DateTime lastHeartbeatAt,
    required String activityStatus,
  });

  Future<DeviceModel?> getDevice({
    required String userId,
    required String deviceId,
  });

  Stream<List<DeviceModel>> watchDevices({required String userId});
}

class DeviceRemoteDataSourceImpl implements DeviceRemoteDataSource {
  DeviceRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _devices(String userId) {
    return _firestore.collection('users').doc(userId).collection('devices');
  }

  @override
  Future<void> upsertDevice({
    required String userId,
    required DeviceModel device,
  }) async {
    try {
      await _devices(userId).doc(device.id).set(
            device.toFirestore(),
            SetOptions(merge: true),
          );
    } catch (e) {
      throw DeviceException('Failed to upsert device: $e');
    }
  }

  @override
  Future<void> updateActivityTimestamps({
    required String userId,
    required String deviceId,
    required DateTime lastActiveAt,
    required DateTime lastHeartbeatAt,
    required String activityStatus,
  }) async {
    try {
      await _devices(userId).doc(deviceId).set(
        {
          'lastActiveAt': Timestamp.fromDate(lastActiveAt.toUtc()),
          'lastHeartbeatAt': Timestamp.fromDate(lastHeartbeatAt.toUtc()),
          'activityStatus': activityStatus,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      throw DeviceException('Failed to update device activity: $e');
    }
  }

  @override
  Future<DeviceModel?> getDevice({
    required String userId,
    required String deviceId,
  }) async {
    try {
      final snapshot = await _devices(userId).doc(deviceId).get();
      if (!snapshot.exists || snapshot.data() == null) return null;
      return DeviceModel.fromFirestore(snapshot.id, snapshot.data()!);
    } catch (e) {
      throw DeviceException('Failed to load device: $e');
    }
  }

  @override
  Stream<List<DeviceModel>> watchDevices({required String userId}) {
    return _devices(userId).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => DeviceModel.fromFirestore(doc.id, doc.data()))
          .toList();
    });
  }
}
