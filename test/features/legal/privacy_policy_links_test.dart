import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/constants/routes.dart';
import 'package:new_words/common/navigation/app_navigator.dart';
import 'package:new_words/features/legal/presentation/privacy_policy_redirect_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/main.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/session_expiry_navigation_test.mocks.dart';
import 'recording_legal_link_launcher.dart';

const _policyAddress = 'https://shukelabs.com/newwords/privacy/';

void main() {
  Future<void> pumpRedirect(WidgetTester tester, LegalLinkLauncher launcher) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PrivacyPolicyRedirectScreen(legalLinkLauncher: launcher),
        ),
      );

  testWidgets('the redirect screen opens the policy page once by itself', (
    tester,
  ) async {
    final launcher = RecordingLegalLinkLauncher();
    await pumpRedirect(tester, launcher);
    await tester.pumpAndSettle();
    expect(launcher.opened, [Uri.parse(_policyAddress)]);

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(launcher.opened, hasLength(2));
    expect(launcher.opened.last, Uri.parse(_policyAddress));
  });

  testWidgets('the redirect screen says when the page cannot be opened', (
    tester,
  ) async {
    await pumpRedirect(tester, RecordingLegalLinkLauncher(succeeds: false));
    await tester.pump();
    expect(find.text('Could not open the legal link.'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
  });

  testWidgets('the app sends /privacy-policy to the redirect screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await GetIt.I.reset();
    addTearDown(GetIt.I.reset);
    final accountService = MockAccountServiceV2();
    when(accountService.isValidToken()).thenAnswer((_) async => false);
    when(
      accountService.setUserSession(tokenFromInit: anyNamed('tokenFromInit')),
    ).thenAnswer((_) async {});
    GetIt.I.registerSingleton<AccountServiceV2>(accountService);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider(create: (_) => ThemeModeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(Routes.privacyPolicy, '/privacy-policy');
    AppNavigator.key.currentState!.pushNamed(Routes.privacyPolicy);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final screen = tester.widget<PrivacyPolicyRedirectScreen>(
      find.byType(PrivacyPolicyRedirectScreen),
    );
    expect(screen.legalLinkLauncher, isA<SameTabLegalLinkLauncher>());
  });

  test(
    'the old web address redirects without a script and holds no policy',
    () {
      final html = File(
        'web/privacy-policy/index.html',
      ).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');

      expect(
        html,
        contains('http-equiv="refresh" content="0; url=$_policyAddress"'),
      );
      expect(html, contains('<link rel="canonical" href="$_policyAddress"'));
      expect(html, contains('<a href="$_policyAddress">'));
      expect(html, isNot(contains('<script')));
      expect(html, isNot(contains('<h2')));
    },
  );
}
