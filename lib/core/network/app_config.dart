/// Immutable runtime configuration (resolved from defaults + Remote Config).
class AppConfig {
  const AppConfig({
    required this.domainName,
    required this.baseUrl,
    this.appVersion = '1.4.5',
    this.onlineVersion = 1,
    this.googleClientId = _defaultGoogleClientId,
    this.googleServerClientId = _defaultGoogleServerClientId,
  });

  static const String defaultDomain = 'https://naseh-digital.com';
  static const String defaultBaseUrl = '$defaultDomain/api/';
  static const String _defaultGoogleClientId =
      '592797921749-ahf51bgh3geefcj79heijfimscgecvte.apps.googleusercontent.com';
  static const String _defaultGoogleServerClientId =
      '592797921749-13pbivaqgckavcbuc3b7puqcoecjbf3g.apps.googleusercontent.com';

  factory AppConfig.defaults() =>
      const AppConfig(domainName: defaultDomain, baseUrl: defaultBaseUrl);

  final String domainName;
  final String baseUrl;
  final String appVersion;
  final int onlineVersion;
  final String googleClientId;
  final String googleServerClientId;

  /// Build number of this app, compared against [onlineVersion].
  static const int buildNumber = 1;

  bool get isUpdateAvailable => onlineVersion > buildNumber;

  String get imagesBaseUrl => '${baseUrl}images/';

  String get voicesBaseUrl => '${baseUrl}voices/';
}
