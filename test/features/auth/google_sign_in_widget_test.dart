import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/settings_api_v2.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/features/auth/presentation/login_screen.dart';
import 'package:new_words/features/auth/presentation/register_page.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/google_auth_service.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session_expiry_navigation_test.mocks.dart';

class _TestSettingsService extends SettingsServiceV2 {
  _TestSettingsService()
    : super(settingsApi: SettingsApiV2(Dio()), logger: null);

  @override
  Future<List<Language>> getSupportedLanguages() async => const [
    Language(code: 'en', name: 'English'),
    Language(code: 'es', name: 'Spanish'),
  ];
}

class _FakeGoogleAuthService extends GoogleAuthService {
  _FakeGoogleAuthService(this.idToken);

  final String? idToken;
  int signInCalls = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<String?> signInWithButton() async {
    signInCalls++;
    return idToken;
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  late MockAccountServiceV2 accountService;
  late _FakeGoogleAuthService googleAuthService;

  setUp(() async {
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues({});
    accountService = MockAccountServiceV2();
    googleAuthService = _FakeGoogleAuthService('google-id-token');
    when(accountService.isValidToken()).thenAnswer((_) async => false);
    when(
      accountService.setUserSession(tokenFromInit: anyNamed('tokenFromInit')),
    ).thenAnswer((_) async {});
    GetIt.I.registerSingleton<AccountServiceV2>(accountService);
    GetIt.I.registerSingleton<GoogleAuthService>(googleAuthService);
    GetIt.I.registerSingleton<SettingsServiceV2>(_TestSettingsService());
  });

  tearDown(() async {
    await GetIt.I.reset();
  });

  void useTallView(WidgetTester tester) {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: MaterialApp(
          theme: newWordsTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpRegister(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: MaterialApp(
          theme: newWordsTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RegisterPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> selectLanguages(WidgetTester tester) async {
    final dropdowns = find.byType(DropdownButtonFormField<String>);
    await tester.tap(dropdowns.at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pump();

    await tester.tap(dropdowns.at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spanish').last);
    await tester.pump();
  }

  testWidgets('login exposes Google and forwards its ID token', (tester) async {
    useTallView(tester);
    when(
      accountService.googleLogin(
        'google-id-token',
        nativeLanguage: null,
        learningLanguage: null,
      ),
    ).thenAnswer((_) async {});
    when(accountService.getToken()).thenAnswer((_) async => 'session-token');

    await pumpLogin(tester);
    expect(find.text('Continue with Google'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Continue with Google'),
    );
    await tester.pumpAndSettle();

    expect(googleAuthService.signInCalls, 1);
    verify(
      accountService.googleLogin(
        'google-id-token',
        nativeLanguage: null,
        learningLanguage: null,
      ),
    ).called(1);
  });

  testWidgets('login shows the server message for an invalid Google token', (
    tester,
  ) async {
    useTallView(tester);
    const message = 'Invalid or expired sign-in ID token';
    when(
      accountService.googleLogin(
        'google-id-token',
        nativeLanguage: null,
        learningLanguage: null,
      ),
    ).thenThrow(const ApiBusinessException(message));

    await pumpLogin(tester);
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Continue with Google'),
    );
    await tester.pumpAndSettle();

    expect(find.text(message), findsOneWidget);
  });

  testWidgets('register forwards both selected languages to Google login', (
    tester,
  ) async {
    useTallView(tester);
    when(
      accountService.googleLogin(
        'google-id-token',
        nativeLanguage: 'en',
        learningLanguage: 'es',
      ),
    ).thenAnswer((_) async {});
    when(accountService.getToken()).thenAnswer((_) async => 'session-token');

    await pumpRegister(tester);
    await selectLanguages(tester);
    expect(find.text('Continue with Google'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Continue with Google'),
    );
    await tester.pumpAndSettle();

    verify(
      accountService.googleLogin(
        'google-id-token',
        nativeLanguage: 'en',
        learningLanguage: 'es',
      ),
    ).called(1);
  });
}
