import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/settings_api_v2.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/features/auth/presentation/register_page.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../mocks/mock_app_logger.dart';
import 'session_expiry_navigation_test.mocks.dart';

class _TestSettingsService extends SettingsServiceV2 {
  _TestSettingsService()
    : super(settingsApi: SettingsApiV2(Dio()), logger: MockAppLogger());

  Completer<void>? loadGate;

  @override
  Future<List<Language>> getSupportedLanguages() async {
    await loadGate?.future;
    return const [
      Language(code: 'en', name: 'English'),
      Language(code: 'es', name: 'Spanish'),
    ];
  }
}

void main() {
  late MockAccountServiceV2 accountService;
  late _TestSettingsService settingsService;

  setUp(() async {
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues({});
    accountService = MockAccountServiceV2();
    settingsService = _TestSettingsService();
    when(accountService.isValidToken()).thenAnswer((_) async => false);
    when(
      accountService.setUserSession(tokenFromInit: anyNamed('tokenFromInit')),
    ).thenAnswer((_) async {});
    GetIt.I.registerSingleton<AccountServiceV2>(accountService);
    GetIt.I.registerSingleton<SettingsServiceV2>(settingsService);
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

  Future<void> pumpRegister(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    final authProvider = AuthProvider();
    addTearDown(authProvider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: authProvider,
        child: MaterialApp(
          theme: newWordsTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routes: {
            '/login': (_) => const Scaffold(body: Text('login destination')),
          },
          home: const RegisterPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fillRegistration(WidgetTester tester) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'person@example.com');
    await tester.enterText(fields.at(1), 'secret');
    await tester.enterText(fields.at(2), 'secret');
  }

  bool passwordIsObscured(WidgetTester tester, Finder formField) {
    final textField = tester.widget<TextField>(
      find.descendant(of: formField, matching: find.byType(TextField)),
    );
    return textField.obscureText;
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

  Future<void> selectSameLanguages(WidgetTester tester) async {
    final dropdowns = find.byType(DropdownButtonFormField<String>);
    for (final dropdown in [dropdowns.at(0), dropdowns.at(1)]) {
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('English').last);
      await tester.pump();
    }
  }

  testWidgets('uses the themed mascot and preserves register field order', (
    tester,
  ) async {
    useTallView(tester);
    await pumpRegister(tester);

    expect(find.byType(Hedgehog), findsOneWidget);
    expect(find.text('New Words'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(2));
    expect(find.widgetWithText(ElevatedButton, 'Register'), findsOneWidget);

    final input = tester.widget<InputDecorator>(
      find.byType(InputDecorator).first,
    );
    expect(input.decoration.filled, isTrue);
    expect(input.decoration.border, isA<OutlineInputBorder>());

    final fields = find.byType(TextFormField);
    expect(passwordIsObscured(tester, fields.at(1)), isTrue);
    expect(passwordIsObscured(tester, fields.at(2)), isTrue);
  });

  testWidgets(
    'keeps the language-loading spinner visible until languages load',
    (tester) async {
      useTallView(tester);
      settingsService.loadGate = Completer<void>();
      final authProvider = AuthProvider();
      addTearDown(authProvider.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: authProvider,
          child: MaterialApp(
            theme: newWordsTheme(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RegisterPage(),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CircularProgressIndicator &&
              widget.semanticsLabel == 'Loading languages...',
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(ElevatedButton, 'Register'), findsNothing);

      settingsService.loadGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(2));
      expect(find.widgetWithText(ElevatedButton, 'Register'), findsOneWidget);
    },
  );

  testWidgets('submits from confirm-password and replaces the button', (
    tester,
  ) async {
    useTallView(tester);
    final registerGate = Completer<void>();
    when(
      accountService.register(any, any, any, any),
    ).thenAnswer((_) => registerGate.future);
    when(accountService.getToken()).thenAnswer((_) async => 'test-token');
    await pumpRegister(tester);
    await fillRegistration(tester);
    await selectLanguages(tester);

    await tester.tap(find.byType(TextFormField).at(2));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    verify(
      accountService.register('person@example.com', 'secret', 'en', 'es'),
    ).called(1);
    expect(find.widgetWithText(ElevatedButton, 'Register'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    registerGate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('accepts identical native and learning languages', (
    tester,
  ) async {
    useTallView(tester);
    when(accountService.register(any, any, any, any)).thenAnswer((_) async {});
    when(accountService.getToken()).thenAnswer((_) async => 'test-token');
    await pumpRegister(tester);
    await fillRegistration(tester);
    await selectSameLanguages(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pumpAndSettle();

    verify(
      accountService.register('person@example.com', 'secret', 'en', 'en'),
    ).called(1);
  });

  testWidgets('validates both language dropdowns before registering', (
    tester,
  ) async {
    useTallView(tester);
    await pumpRegister(tester);
    await fillRegistration(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pump();

    expect(find.text('Please select a language'), findsNWidgets(2));
    verifyNever(accountService.register(any, any, any, any));
  });

  testWidgets('keeps the registration validators wired to the controller', (
    tester,
  ) async {
    useTallView(tester);
    await pumpRegister(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);
    verifyNever(accountService.register(any, any, any, any));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'person@example.com');
    await tester.enterText(fields.at(1), 'secret');
    await tester.enterText(fields.at(2), 'different');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pump();

    expect(find.text('Passwords do not match'), findsOneWidget);
    verifyNever(accountService.register(any, any, any, any));
  });

  testWidgets('trims the email but not the password', (tester) async {
    useTallView(tester);
    when(accountService.register(any, any, any, any)).thenAnswer((_) async {});
    when(accountService.getToken()).thenAnswer((_) async => 'test-token');
    await pumpRegister(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), ' a@foo.com ');
    await tester.enterText(fields.at(1), ' secret ');
    await tester.enterText(fields.at(2), ' secret ');
    await selectLanguages(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pumpAndSettle();

    verify(
      accountService.register('a@foo.com', ' secret ', 'en', 'es'),
    ).called(1);
  });

  for (final (email, message) in [
    ('   ', 'Please enter your email'),
    ('a@b', 'Please enter a valid email'),
    ('a b@foo.com', 'Please enter a valid email'),
    ('a@@foo.com', 'Please enter a valid email'),
  ]) {
    testWidgets('the email "$email" shows a message and sends nothing', (
      tester,
    ) async {
      useTallView(tester);
      await pumpRegister(tester);
      await fillRegistration(tester);
      // Only the email may stop this form.
      await selectLanguages(tester);
      await tester.enterText(find.byType(TextFormField).at(0), email);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.pump();

      expect(find.text(message), findsOneWidget);
      verifyNever(accountService.register(any, any, any, any));
    });
  }

  testWidgets('keeps the login destination and registration snackbar error', (
    tester,
  ) async {
    useTallView(tester);
    when(
      accountService.register(any, any, any, any),
    ).thenThrow(Exception('registration failed'));
    await pumpRegister(tester);
    await fillRegistration(tester);
    await selectLanguages(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong. Please try again.'), findsOneWidget);

    await tester.tap(find.text('Already have an account? Login'));
    await tester.pumpAndSettle();
    expect(find.text('login destination'), findsOneWidget);
  });

  testWidgets('renders the register surface in Chinese', (tester) async {
    useTallView(tester);
    await pumpRegister(tester, locale: const Locale('zh'));

    expect(find.text('新单词'), findsOneWidget);
    expect(find.text('注册'), findsWidgets);
    for (final english in [
      'Register',
      'Email',
      'Password',
      'Confirm Password',
      'Which language do you speak?',
      'Which language do you want to learn?',
      'Already have an account? Login',
    ]) {
      expect(find.text(english), findsNothing);
    }
  });
}
