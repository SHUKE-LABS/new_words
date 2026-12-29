import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/common/widgets/download_qr.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/utils/platform_info.dart';

final _code = find.bySemanticsLabel('QR code for the New Words download page');
final _hint = find.text('Scan with your phone to get the app');

void main() {
  Future<void> pumpQr(WidgetTester tester, PlatformInfo platform) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: DownloadQr(platform: platform)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('desktop browsers show the code', (tester) async {
    await pumpQr(tester, PlatformInfo.web);

    expect(_code, findsOneWidget);
    expect(_hint, findsOneWidget);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets(
    'phone browsers do not show the code',
    (tester) async {
      await pumpQr(tester, PlatformInfo.web);

      expect(_code, findsNothing);
      expect(_hint, findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'the apps do not show the code',
    (tester) async {
      for (final platform in [
        PlatformInfo.android,
        PlatformInfo.ios,
        PlatformInfo.macOS,
      ]) {
        await pumpQr(tester, platform);

        expect(_code, findsNothing);
        expect(_hint, findsNothing);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
