import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/app_config.dart';
import 'package:new_words/common/widgets/store_badges.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/platform_info.dart';

import '../../features/legal/recording_legal_link_launcher.dart';

const _play = 'https://play.example/newwords';
const _apple = 'https://apple.example/newwords';

final _playBadge = find.bySemanticsLabel('Google Play');
final _appleBadge = find.bySemanticsLabel('App Store');

void main() {
  tearDown(dotenv.clean);

  Future<RecordingLegalLinkLauncher> pumpBadges(
    WidgetTester tester, {
    String play = '',
    String apple = '',
    PlatformInfo platform = PlatformInfo.web,
  }) async {
    dotenv.testLoad(fileInput: 'GOOGLE_PLAY_URL=$play\nAPP_STORE_URL=$apple\n');
    final launcher = RecordingLegalLinkLauncher();
    await tester.pumpWidget(
      MaterialApp(
        theme: newWordsTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StoreBadges(platform: platform, linkLauncher: launcher),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return launcher;
  }

  test('production settings have the Play address and no App Store one', () {
    dotenv.testLoad(fileInput: File('.env.production').readAsStringSync());

    expect(
      AppConfig.googlePlayUrl,
      'https://play.google.com/store/apps/details?id=com.shukebeta.newwords',
    );
    expect(AppConfig.appStoreUrl, isEmpty);
  });

  testWidgets('an empty address hides its badge', (tester) async {
    await pumpBadges(tester, play: _play);
    expect(_playBadge, findsOneWidget);
    expect(_appleBadge, findsNothing);

    await pumpBadges(tester, apple: _apple);
    expect(_playBadge, findsNothing);
    expect(_appleBadge, findsOneWidget);

    await pumpBadges(tester);
    expect(_playBadge, findsNothing);
    expect(_appleBadge, findsNothing);
  });

  testWidgets('each badge opens its own store', (tester) async {
    final launcher = await pumpBadges(tester, play: _play, apple: _apple);

    await tester.tap(_playBadge);
    await tester.tap(_appleBadge);

    expect(launcher.opened, [Uri.parse(_play), Uri.parse(_apple)]);
  });

  for (final (name, platform) in [
    ('Android', PlatformInfo.android),
    ('iOS', PlatformInfo.ios),
  ]) {
    testWidgets('the $name app has no badges', (tester) async {
      await pumpBadges(tester, play: _play, apple: _apple, platform: platform);

      expect(_playBadge, findsNothing);
      expect(_appleBadge, findsNothing);
    });
  }
}
