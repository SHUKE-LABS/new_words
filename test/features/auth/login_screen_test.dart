import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/constants/routes.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/features/auth/presentation/login_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../legal/recording_legal_link_launcher.dart';
import 'session_expiry_navigation_test.mocks.dart';

void main() {
  late MockAccountServiceV2 accountService;

  setUp(() async {
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues({});
    accountService = MockAccountServiceV2();
    when(accountService.isValidToken()).thenAnswer((_) async => false);
    when(
      accountService.setUserSession(tokenFromInit: anyNamed('tokenFromInit')),
    ).thenAnswer((_) async {});
    GetIt.I.registerSingleton<AccountServiceV2>(accountService);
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

  Future<void> pumpLogin(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    LegalLinkLauncher? legalLinkLauncher,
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
            Routes.register: (_) =>
                const Scaffold(body: Text('register destination')),
          },
          home: LoginScreen(
            legalLinkLauncher:
                legalLinkLauncher ?? RecordingLegalLinkLauncher(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fillLogin(WidgetTester tester) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'person@example.com');
    await tester.enterText(fields.at(1), 'secret');
  }

  bool passwordIsObscured(WidgetTester tester, Finder formField) {
    final textField = tester.widget<TextField>(
      find.descendant(of: formField, matching: find.byType(TextField)),
    );
    return textField.obscureText;
  }

  testWidgets('uses the themed mascot, inputs, and pill action', (
    tester,
  ) async {
    useTallView(tester);
    await pumpLogin(tester);

    expect(find.byType(Hedgehog), findsOneWidget);
    expect(find.text('New Words'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);

    final input = tester.widget<InputDecorator>(
      find.byType(InputDecorator).first,
    );
    expect(input.decoration.filled, isTrue);
    expect(input.decoration.border, isA<OutlineInputBorder>());

    final heading = tester.widget<Text>(find.text('New Words'));
    expect(heading.style?.fontFamily, 'Baloo 2');
    final registerLink = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Don\'t have an account? Register'),
    );
    expect(
      registerLink.style?.foregroundColor?.resolve({}),
      NewWordsColors.light.accent,
    );
  });

  testWidgets('keeps password visibility and keyboard submission loading', (
    tester,
  ) async {
    useTallView(tester);
    final loginGate = Completer<void>();
    when(accountService.login(any, any)).thenAnswer((_) => loginGate.future);
    when(accountService.getToken()).thenAnswer((_) async => 'test-token');
    await pumpLogin(tester);

    final fields = find.byType(TextFormField);
    expect(passwordIsObscured(tester, fields.at(1)), isTrue);
    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pump();
    expect(passwordIsObscured(tester, fields.at(1)), isFalse);

    await fillLogin(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    verify(accountService.login('person@example.com', 'secret')).called(1);
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    loginGate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('keeps the login validators wired to the controller', (
    tester,
  ) async {
    useTallView(tester);
    await pumpLogin(tester);

    final fields = find.byType(TextFormField);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Please enter your email or username'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
    verifyNever(accountService.login(any, any));

    await tester.enterText(fields.at(0), 'not-an-email');
    await tester.enterText(fields.at(1), 'secret');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Please enter a valid email'), findsOneWidget);
    verifyNever(accountService.login(any, any));
  });

  testWidgets('trims the email but not the password', (tester) async {
    useTallView(tester);
    when(accountService.login(any, any)).thenAnswer((_) async {});
    when(accountService.getToken()).thenAnswer((_) async => 'test-token');
    await pumpLogin(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), ' a@foo.com ');
    await tester.enterText(fields.at(1), ' secret ');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    verify(accountService.login('a@foo.com', ' secret ')).called(1);
  });

  for (final (email, message) in [
    ('   ', 'Please enter your email or username'),
    ('a@b', 'Please enter a valid email'),
    ('a b@foo.com', 'Please enter a valid email'),
    ('a@@foo.com', 'Please enter a valid email'),
  ]) {
    testWidgets('the email "$email" shows a message and sends nothing', (
      tester,
    ) async {
      useTallView(tester);
      await pumpLogin(tester);
      await fillLogin(tester);
      await tester.enterText(find.byType(TextFormField).at(0), email);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pump();

      expect(find.text(message), findsOneWidget);
      verifyNever(accountService.login(any, any));
    });
  }

  testWidgets('keeps register and privacy destinations', (tester) async {
    useTallView(tester);
    final launcher = RecordingLegalLinkLauncher();
    await pumpLogin(tester, legalLinkLauncher: launcher);

    await tester.tap(find.text('Don\'t have an account? Register'));
    await tester.pumpAndSettle();
    expect(find.text('register destination'), findsOneWidget);
    Navigator.of(tester.element(find.text('register destination'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(launcher.opened, [
      Uri.parse('https://shukelabs.com/newwords/privacy/'),
    ]);
  });

  testWidgets('surfaces a failed login in a snackbar', (tester) async {
    useTallView(tester);
    when(
      accountService.login(any, any),
    ).thenThrow(Exception('bad credentials'));
    await pumpLogin(tester);
    await fillLogin(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('renders the login surface in Chinese', (tester) async {
    useTallView(tester);
    await pumpLogin(tester, locale: const Locale('zh'));

    expect(find.text('新单词'), findsOneWidget);
    expect(find.text('登录'), findsWidgets);
    for (final english in [
      'Login',
      'Email',
      'Password',
      'Don\'t have an account? Register',
      'Privacy Policy',
    ]) {
      expect(find.text(english), findsNothing);
    }
  });
}
