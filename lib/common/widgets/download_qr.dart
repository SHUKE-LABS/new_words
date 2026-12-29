import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../generated/app_localizations.dart';
import '../../utils/platform_info.dart';

/// A QR code that takes a desktop reader to the app on a phone. It holds
/// `https://shukelabs.com/newwords/`, never a store address, so it stays valid
/// when a store is added. Phones cannot scan their own screen, so phone
/// browsers do not get it.
class DownloadQr extends StatelessWidget {
  const DownloadQr({super.key, this.platform = PlatformInfo.current});

  final PlatformInfo platform;

  /// Four logical pixels for each of the code's 37 modules.
  static const double _size = 148;

  @override
  Widget build(BuildContext context) {
    // On the web this is the system the browser runs on.
    final isPhone =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (!platform.isWeb || isPhone) return const SizedBox.shrink();

    final localizations = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          // The image has its own white background and quiet zone, so it scans
          // in the dark theme too.
          SvgPicture.asset(
            'assets/store/newwords_qr.svg',
            width: _size,
            height: _size,
            semanticsLabel: localizations.downloadQrLabel,
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(localizations.scanToGetApp)),
        ],
      ),
    );
  }
}
