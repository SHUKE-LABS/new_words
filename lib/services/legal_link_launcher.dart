import 'package:url_launcher/url_launcher.dart';

/// The only New Words privacy policy. The app and the store listings link here.
final Uri newWordsPrivacyPolicy = Uri.parse(
  'https://shukelabs.com/newwords/privacy/',
);

abstract class LegalLinkLauncher {
  Future<bool> open(Uri uri);
}

class UrlLauncherLegalLinkLauncher implements LegalLinkLauncher {
  const UrlLauncherLegalLinkLauncher();

  static final Uri appleStandardEula = Uri.parse(
    'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
  );
  static final Uri googlePlayTerms = Uri.parse(
    'https://play.google.com/about/play-terms/',
  );

  @override
  Future<bool> open(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

/// Replaces the web app's own tab, for links that open without a tap: browsers
/// block a new tab in that case.
class SameTabLegalLinkLauncher implements LegalLinkLauncher {
  const SameTabLegalLinkLauncher();

  @override
  Future<bool> open(Uri uri) {
    return launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_self',
    );
  }
}
