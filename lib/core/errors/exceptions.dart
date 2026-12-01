class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => 'AuthException: $message';
}

class DeviceException implements Exception {
  DeviceException(this.message);
  final String message;

  @override
  String toString() => 'DeviceException: $message';
}

class CacheException implements Exception {
  CacheException(this.message);
  final String message;

  @override
  String toString() => 'CacheException: $message';
}
