import 'package:url_launcher/url_launcher.dart';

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
