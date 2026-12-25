import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/settings_api_v2.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/entities/user.dart';
import 'package:new_words/features/auth/presentation/language_setup_screen.dart';
import 'package:new_words/features/auth/presentation/login_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/main.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../mocks/mock_app_logger.dart';
import 'session_expiry_navigation_test.mocks.dart';

class _StubSettingsService extends SettingsServiceV2 {
  _StubSettingsService()
    : super(settingsApi: SettingsApiV2(Dio()), logger: MockAppLogger());

  @override
  Future<List<Language>> getSupportedLanguages() async =>
      LanguageConstants.supportedLanguages;
}

void main() {
  group('language setup after sign-in', () {
    late MockAccountServiceV2 accountService;

    setUp(() {
      SharedPreferences.setMockInitialValues({
        StorageKeys.accessToken: 'stored-token',
      });
      accountService = MockAccountServiceV2();
      when(accountService.isValidToken()).thenAnswer((_) async => true);
      when(
        accountService.setUserSession(tokenFromInit: anyNamed('tokenFromInit')),
      ).thenAnswer((_) async {
        UserSession().token = 'stored-token';
      });
      when(accountService.logout()).thenAnswer((_) async {});
      when(accountService.getMyProfile()).thenAnswer(
        (_) async => User(
          email: 'user@example.com',
          createdAt: 0,
          languageSetupCompleted: false,
        ),
      );
      when(accountService.updateUserLanguages(any, any)).thenAnswer((
        call,
      ) async {
        UserSession().nativeLanguage = call.positionalArguments[0] as String;
        UserSession().currentLearningLanguage =
            call.positionalArguments[1] as String;
        UserSession().languageSetupCompleted = true;
      });

      GetIt.I.reset();
      GetIt.I.registerSingleton<AppLoggerInterface>(MockAppLogger());
      GetIt.I.registerSingleton<AccountServiceV2>(accountService);
      GetIt.I.registerSingleton<SettingsServiceV2>(_StubSettingsService());
    });

    tearDown(() {
      GetIt.I.reset();
      UserSession()
        ..token = null
        ..nativeLanguage = null
        ..currentLearningLanguage = null
        ..languageSetupCompleted = null;
    });

    Future<void> pumpApp(
      WidgetTester tester, {
      required String native,
      required String learning,
      required bool? completed,
    }) async {
      UserSession()
        ..nativeLanguage = native
        ..currentLearningLanguage = learning
        ..languageSetupCompleted = completed;
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LocaleProvider()),
            ChangeNotifierProvider(create: (_) => ThemeModeProvider()),
            ChangeNotifierProvider(create: (_) => AuthProvider()),
          ],
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: LocaleProvider.supportedLocales,
            home: AuthWrapper(
              authenticatedBuilder: (_) => const Scaffold(body: Text('shell')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    void useDeviceLocale(WidgetTester tester, Locale locale) {
      tester.platformDispatcher.localeTestValue = locale;
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    }

    testWidgets('a new account chooses languages, then enters the app', (
      tester,
    ) async {
      useDeviceLocale(tester, const Locale('zh', 'CN'));
      await pumpApp(tester, native: 'en', learning: 'en', completed: false);

      expect(find.byType(LanguageSetupScreen), findsOneWidget);
      expect(find.text('shell'), findsNothing);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      verify(accountService.updateUserLanguages('zh-CN', 'en')).called(1);
      expect(find.byType(LanguageSetupScreen), findsNothing);
      expect(find.text('shell'), findsOneWidget);
    });

    testWidgets('an unchanged en/en choice completes mandatory onboarding', (
      tester,
    ) async {
      useDeviceLocale(tester, const Locale('en'));
      await pumpApp(tester, native: 'en', learning: 'en', completed: false);

      expect(find.byType(LanguageSetupScreen), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
      await tester.pumpAndSettle();

      verify(accountService.updateUserLanguages('en', 'en')).called(1);
      expect(find.byType(LanguageSetupScreen), findsNothing);
      expect(find.text('shell'), findsOneWidget);
    });

    testWidgets('a failed save keeps the choice on screen', (tester) async {
      when(
        accountService.updateUserLanguages(any, any),
      ).thenAnswer((_) async => throw Exception('offline'));
      await pumpApp(tester, native: 'en', learning: 'en', completed: false);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.byType(LanguageSetupScreen), findsOneWidget);
      expect(
        find.textContaining('Something went wrong. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('the only other way out is signing out', (tester) async {
      await pumpApp(tester, native: 'en', learning: 'en', completed: false);

      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();

      verify(accountService.logout()).called(1);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('an account with two languages goes straight in', (
      tester,
    ) async {
      await pumpApp(tester, native: 'zh-CN', learning: 'en', completed: true);

      expect(find.byType(LanguageSetupScreen), findsNothing);
      expect(find.text('shell'), findsOneWidget);
    });

    testWidgets('legacy equal languages do not imply pending setup', (
      tester,
    ) async {
      await pumpApp(tester, native: 'en', learning: 'en', completed: null);

      expect(find.byType(LanguageSetupScreen), findsNothing);
      expect(find.text('shell'), findsOneWidget);
    });

    testWidgets('server completion clears a stale pending restart state', (
      tester,
    ) async {
      when(accountService.getMyProfile()).thenAnswer(
        (_) async => User(
          email: 'user@example.com',
          createdAt: 0,
          languageSetupCompleted: true,
        ),
      );
      await pumpApp(tester, native: 'en', learning: 'en', completed: false);

      expect(find.byType(LanguageSetupScreen), findsNothing);
      expect(find.text('shell'), findsOneWidget);
      expect(UserSession().languageSetupCompleted, isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(StorageKeys.userLanguageSetupCompleted), isTrue);
    });

    testWidgets(
      'an old pending profile response cannot undo a successful save',
      (tester) async {
        final profile = Completer<User>();
        when(accountService.getMyProfile()).thenAnswer((_) => profile.future);

        await pumpApp(tester, native: 'en', learning: 'en', completed: false);
        await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
        await tester.pumpAndSettle();

        expect(UserSession().languageSetupCompleted, isTrue);
        expect(find.text('shell'), findsOneWidget);

        profile.complete(
          User(
            email: 'user@example.com',
            createdAt: 0,
            languageSetupCompleted: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(UserSession().languageSetupCompleted, isTrue);
        expect(find.text('shell'), findsOneWidget);
      },
    );
  });

  test('the device language maps to a supported language code', () {
    String map(Locale locale) => LanguageSetupScreen.nativeLanguageFor(locale);

    expect(map(const Locale('ja', 'JP')), 'ja');
    expect(map(const Locale('zh', 'CN')), 'zh-CN');
    expect(map(const Locale('zh', 'HK')), 'zh-TW');
    expect(
      map(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')),
      'zh-TW',
    );
    expect(
      map(
        const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hans',
          countryCode: 'HK',
        ),
      ),
      'zh-CN',
    );
  });
}
