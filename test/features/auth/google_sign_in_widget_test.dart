import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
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
import 'package:new_words/services/apple_auth_service.dart';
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

class _FakeAppleAuthService extends AppleAuthService {
  _FakeAppleAuthService(this.credential);

  AppleAuthCredential? credential;
  int signInCalls = 0;

  @override
  bool get isAvailable => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<AppleAuthCredential?> signInWithButton() async {
    signInCalls++;
    return credential;
  }
}

void main() {
  late MockAccountServiceV2 accountService;
  late _FakeGoogleAuthService googleAuthService;
  late _FakeAppleAuthService appleAuthService;

  setUp(() async {
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues({});
    accountService = MockAccountServiceV2();
    googleAuthService = _FakeGoogleAuthService('google-id-token');
    appleAuthService = _FakeAppleAuthService(
      const AppleAuthCredential(
        identityToken: 'apple-id-token',
        authorizationCode: 'apple-authorization-code',
      ),
    );
    when(accountService.isValidToken()).thenAnswer((_) async => false);
    when(
      accountService.setUserSession(tokenFromInit: anyNamed('tokenFromInit')),
    ).thenAnswer((_) async {});
    GetIt.I.registerSingleton<AccountServiceV2>(accountService);
    GetIt.I.registerSingleton<GoogleAuthService>(googleAuthService);
    GetIt.I.registerSingleton<AppleAuthService>(appleAuthService);
    GetIt.I.registerSingleton<SettingsServiceV2>(_TestSettingsService());
  });

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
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

  Future<void> withTargetPlatform(
    TargetPlatform platform,
    Future<void> Function() body,
  ) async {
    debugDefaultTargetPlatformOverride = platform;
    try {
      await body();
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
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

  testWidgets('login exposes Apple and forwards both credentials', (
    tester,
  ) async {
    await withTargetPlatform(TargetPlatform.iOS, () async {
      useTallView(tester);
      when(
        accountService.appleLogin('apple-id-token', 'apple-authorization-code'),
      ).thenAnswer((_) async {});
      when(accountService.getToken()).thenAnswer((_) async => 'session-token');

      await pumpLogin(tester);
      expect(find.text('Sign in with Apple'), findsOneWidget);

      await tester.tap(find.text('Sign in with Apple'));
      await tester.pumpAndSettle();

      expect(appleAuthService.signInCalls, 1);
      verify(
        accountService.appleLogin('apple-id-token', 'apple-authorization-code'),
      ).called(1);
    });
  });

  testWidgets('Apple cancellation leaves login without an error banner', (
    tester,
  ) async {
    await withTargetPlatform(TargetPlatform.iOS, () async {
      useTallView(tester);
      appleAuthService.credential = null;

      await pumpLogin(tester);
      await tester.tap(find.text('Sign in with Apple'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      verifyNever(accountService.appleLogin(any, any));
    });
  });

  testWidgets('login shows the server message for an invalid Apple token', (
    tester,
  ) async {
    await withTargetPlatform(TargetPlatform.iOS, () async {
      useTallView(tester);
      const message = 'Invalid or expired sign-in ID token';
      when(
        accountService.appleLogin('apple-id-token', 'apple-authorization-code'),
      ).thenThrow(const ApiBusinessException(message));

      await pumpLogin(tester);
      await tester.tap(find.text('Sign in with Apple'));
      await tester.pumpAndSettle();

      expect(find.text(message), findsOneWidget);
    });
  });

  testWidgets('register Apple login uses the server default languages', (
    tester,
  ) async {
    await withTargetPlatform(TargetPlatform.iOS, () async {
      useTallView(tester);
      when(
        accountService.appleLogin('apple-id-token', 'apple-authorization-code'),
      ).thenAnswer((_) async {});
      when(accountService.getToken()).thenAnswer((_) async => 'session-token');

      await pumpRegister(tester);
      expect(find.text('Sign in with Apple'), findsOneWidget);

      await tester.tap(find.text('Sign in with Apple'));
      await tester.pumpAndSettle();

      verify(
        accountService.appleLogin('apple-id-token', 'apple-authorization-code'),
      ).called(1);
    });
  });

  testWidgets('register Apple cancellation leaves no error or API call', (
    tester,
  ) async {
    await withTargetPlatform(TargetPlatform.iOS, () async {
      useTallView(tester);
      appleAuthService.credential = null;

      await pumpRegister(tester);
      await tester.tap(find.text('Sign in with Apple'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      verifyNever(accountService.appleLogin(any, any));
    });
  });

  testWidgets('login hides Apple on non-iOS platforms', (tester) async {
    await withTargetPlatform(TargetPlatform.android, () async {
      useTallView(tester);

      await pumpLogin(tester);

      expect(find.text('Sign in with Apple'), findsNothing);
      expect(find.text('Continue with Google'), findsOneWidget);
    });
  });

  testWidgets('register hides Apple on non-iOS platforms', (tester) async {
    await withTargetPlatform(TargetPlatform.android, () async {
      useTallView(tester);

      await pumpRegister(tester);

      expect(find.text('Sign in with Apple'), findsNothing);
      expect(find.text('Continue with Google'), findsOneWidget);
    });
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
