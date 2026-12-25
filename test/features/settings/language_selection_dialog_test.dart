import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/apis/settings_api_v2.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/features/settings/presentation/language_selection_dialog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/settings_service_v2.dart';

import '../../mocks/mock_app_logger.dart';

class _FakeSettingsService extends SettingsServiceV2 {
  _FakeSettingsService()
    : super(settingsApi: SettingsApiV2(Dio()), logger: MockAppLogger());

  @override
  Future<List<Language>> getSupportedLanguages() async => const [
    Language(code: 'en', name: 'English'),
    Language(code: 'zh', name: 'Chinese'),
  ];
}

void main() {
  setUp(() async {
    await GetIt.I.reset();
    GetIt.I.registerSingleton<SettingsServiceV2>(_FakeSettingsService());
  });

  tearDown(() async => GetIt.I.reset());

  testWidgets('a failed save shows only the error message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: LanguageSelectionDialog(
            currentNativeLanguage: 'zh',
            currentLearningLanguage: 'en',
            onLanguagesSelected: (_, __) async =>
                throw const NetworkException(
    'Connection error.',
    kind: NetworkFailureKind.noConnection,
  ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    Finder inSnackBar(String text) => find.descendant(
      of: find.byType(SnackBar),
      matching: find.textContaining(text),
    );
    expect(inSnackBar('Please check your internet connection.'), findsOneWidget);
    expect(inSnackBar('NetworkException'), findsNothing);
    expect(inSnackBar('Status:'), findsNothing);
  });
}
