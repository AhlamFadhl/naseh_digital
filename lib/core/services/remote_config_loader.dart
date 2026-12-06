import 'dart:developer' as developer;

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:naseh_digital/core/network/app_config.dart';

/// Loads [AppConfig] from Firebase Remote Config, falling back to defaults.
class RemoteConfigLoader {
  RemoteConfigLoader(this._remoteConfig);

  final FirebaseRemoteConfig _remoteConfig;

  Future<AppConfig> load() async {
    final defaults = AppConfig.defaults();
    try {
      await _fetch();
      return _buildConfig(defaults);
    } catch (e, st) {
      developer.log('Remote config unavailable', error: e, stackTrace: st);
      return defaults;
    }
  }

  Future<void> _fetch() async {
    await _remoteConfig.ensureInitialized();
    await _remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: Duration.zero,
      ),
    );
    await _remoteConfig.fetchAndActivate();
  }

  AppConfig _buildConfig(AppConfig defaults) {
    final domain = _remoteConfig.getString('domain_name');
    final path = _remoteConfig.getString('path_url');
    final version = _remoteConfig.getInt('ver_no');
    final resolvedDomain = domain.isEmpty ? defaults.domainName : domain;
    return AppConfig(
      domainName: resolvedDomain,
      baseUrl: path.isEmpty ? defaults.baseUrl : '$resolvedDomain/$path',
      onlineVersion: version == 0 ? defaults.onlineVersion : version,
    );
  }
}
