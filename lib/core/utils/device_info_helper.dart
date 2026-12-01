import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DevicePlatformInfo {
  const DevicePlatformInfo({
    required this.platform,
    required this.name,
    required this.model,
  });

  final String platform;
  final String name;
  final String model;
}

class DeviceInfoHelper {
  DeviceInfoHelper({DeviceInfoPlugin? plugin})
      : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;

  Future<DevicePlatformInfo> load() async {
    if (kIsWeb) {
      final info = await _plugin.webBrowserInfo;
      return DevicePlatformInfo(
        platform: 'web',
        name: info.browserName.name,
        model: info.userAgent ?? 'web',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final info = await _plugin.androidInfo;
        return DevicePlatformInfo(
          platform: 'android',
          name: info.model,
          model: '${info.manufacturer} ${info.model}',
        );
      case TargetPlatform.iOS:
        final info = await _plugin.iosInfo;
        return DevicePlatformInfo(
          platform: 'ios',
          name: info.name,
          model: info.utsname.machine,
        );
      case TargetPlatform.macOS:
        final info = await _plugin.macOsInfo;
        return DevicePlatformInfo(
          platform: 'macos',
          name: info.computerName,
          model: info.model,
        );
      case TargetPlatform.windows:
        final info = await _plugin.windowsInfo;
        return DevicePlatformInfo(
          platform: 'windows',
          name: info.computerName,
          model: info.productName,
        );
      case TargetPlatform.linux:
        final info = await _plugin.linuxInfo;
        return DevicePlatformInfo(
          platform: 'linux',
          name: info.name,
          model: info.prettyName,
        );
      default:
        return DevicePlatformInfo(
          platform: Platform.operatingSystem,
          name: Platform.operatingSystem,
          model: Platform.operatingSystemVersion,
        );
    }
  }
}
