import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

abstract class DeviceInfoService {
  Future<String?> getDeviceId();
}

class DeviceInfoPlusService implements DeviceInfoService {
  DeviceInfoPlusService(this._plugin);

  final DeviceInfoPlugin _plugin;

  @override
  Future<String?> getDeviceId() async {
    if (Platform.isAndroid) return (await _plugin.androidInfo).id;
    if (Platform.isIOS) return (await _plugin.iosInfo).identifierForVendor;
    return null;
  }
}
