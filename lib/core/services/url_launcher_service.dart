import 'package:url_launcher/url_launcher.dart';

abstract class UrlLauncherService {
  Future<void> open(String url);
}

class DefaultUrlLauncherService implements UrlLauncherService {
  const DefaultUrlLauncherService();

  @override
  Future<void> open(String url) async {
    await launchUrl(Uri.parse(url));
  }
}
