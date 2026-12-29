import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app_config.dart';
import '../../features/legal/presentation/open_legal_link.dart';
import '../../generated/app_localizations.dart';
import '../../services/legal_link_launcher.dart';
import '../../theme/new_words_theme.dart';
import '../../utils/platform_info.dart';

/// Official store badges that lead web visitors to the phone app. A store
/// without a configured address has no badge.
class StoreBadges extends StatelessWidget {
  const StoreBadges({
    super.key,
    this.platform = PlatformInfo.current,
    this.linkLauncher = const UrlLauncherLegalLinkLauncher(),
  });

  final PlatformInfo platform;
  final LegalLinkLauncher linkLauncher;

  /// Whether [build] shows at least one badge on [platform].
  static bool isAvailable(PlatformInfo platform) =>
      platform.isWeb &&
      (AppConfig.googlePlayUrl.isNotEmpty || AppConfig.appStoreUrl.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    if (!isAvailable(platform)) return const SizedBox.shrink();

    final localizations = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (AppConfig.googlePlayUrl.isNotEmpty)
          _badge(
            context,
            label: localizations.googlePlay,
            url: AppConfig.googlePlayUrl,
            image: Image.asset('assets/store/google_play_badge.png'),
          ),
        if (AppConfig.appStoreUrl.isNotEmpty)
          _badge(
            context,
            label: localizations.appStore,
            url: AppConfig.appStoreUrl,
            image: SvgPicture.asset('assets/store/app_store_badge.svg'),
          ),
      ],
    );
  }

  Widget _badge(
    BuildContext context, {
    required String label,
    required String url,
    required Widget image,
  }) {
    return Semantics(
      // Its own node, or a screen reader merges the badge into nearby text.
      container: true,
      button: true,
      label: label,
      child: InkWell(
        borderRadius: context.newWordsRadii.input,
        onTap: () => openLegalLink(context, linkLauncher, Uri.parse(url)),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: SizedBox(height: 52, child: image),
        ),
      ),
    );
  }
}
