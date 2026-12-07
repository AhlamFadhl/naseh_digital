import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/network/app_config.dart';

/// Builds the absolute URL of an image stored on the server.
String resolveImageUrl(String relativePath) {
  return '${sl<AppConfig>().imagesBaseUrl}$relativePath';
}

/// Builds the absolute URL of a voice message stored on the server.
String resolveVoiceUrl(String relativePath) {
  if (relativePath.startsWith('http://') ||
      relativePath.startsWith('https://')) {
    return relativePath;
  }
  return '${sl<AppConfig>().voicesBaseUrl}$relativePath';
}
