import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/reporting/presentation/report_content_dialog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/content_report_service.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/theme/new_words_theme.dart';

class _RecordingLauncher implements LegalLinkLauncher {
  _RecordingLauncher({this.result = true});

  final bool result;
  Uri? opened;

  @override
  Future<bool> open(Uri uri) async {
    opened = uri;
    return result;
  }
}

Story _story() => Story(
  id: 42,
  userId: 7,
  content: 'A real generated story with a moonlit bridge.',
  storyWords: 'moon,bridge',
  learningLanguage: 'en',
  favoriteCount: 0,
  createdAt: 1700000000,
  providerModelName: 'test-model',
);

WordExplanation _explanation() => WordExplanation(
  id: 9,
  wordCollectionId: 7,
  wordText: 'bridge',
  learningLanguage: 'en',
  explanationLanguage: 'zh',
  markdownExplanation: 'A real generated explanation for **bridge**.',
  createdAt: 1700000000,
  updatedAt: 1700000000,
  providerModelName: 'test-model',
);

Widget _app(Widget child) {
  return MaterialApp(
    theme: newWordsTheme(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  test('builds a mailto report with the complete story payload', () {
    final uri = ContentReportService.buildMailtoUri(
      content: ReportableContent.story(_story()),
      reason: ContentReportReason.other,
      note: 'This is the real validation example.',
    );

    expect(uri.scheme, 'mailto');
    expect(uri.path, ContentReportService.supportEmail);
    expect(uri.queryParameters['subject'], 'New Words AI story report #42');
    final body = uri.queryParameters['body']!;
    expect(body, contains('Content type: story'));
    expect(body, contains('Content ID: 42'));
    expect(body, contains('Reason: other'));
    expect(body, contains('This is the real validation example.'));
    expect(body, contains(_story().content));
    expect(uri.toString(), contains('%20'));
    expect(uri.toString(), isNot(contains('+')));
  });

  test('includes the current explanation fields in a report', () {
    final uri = ContentReportService.buildMailtoUri(
      content: ReportableContent.wordExplanation(_explanation()),
      reason: ContentReportReason.wrong,
    );

    final body = uri.queryParameters['body']!;
    expect(body, contains('Content type: word explanation'));
    expect(body, contains('Content ID: 9'));
    expect(body, contains('Reason: wrong'));
    expect(body, contains('Word: bridge'));
    expect(body, contains(_explanation().markdownExplanation));
  });

  testWidgets('offers all reasons and opens the completed report email', (
    tester,
  ) async {
    final launcher = _RecordingLauncher();
    await tester.pumpWidget(
      _app(
        ReportContentButton(
          content: ReportableContent.story(_story()),
          launcher: launcher,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Report'));
    await tester.pumpAndSettle();

    expect(find.text('Report AI-generated content'), findsOneWidget);
    expect(find.text('Offensive'), findsOneWidget);

    await tester.tap(find.byKey(const Key('report_reason')));
    await tester.pumpAndSettle();
    expect(find.text('Wrong or misleading'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);
    await tester.tap(find.text('Wrong or misleading'));
    await tester.enterText(
      find.byType(TextField),
      'This is the real validation example.',
    );
    await tester.tap(find.text('Open email'));
    await tester.pumpAndSettle();

    expect(launcher.opened, isNotNull);
    expect(
      launcher.opened!.queryParameters['body'],
      allOf(
        contains('Reason: wrong'),
        contains('This is the real validation example.'),
        contains(_story().content),
      ),
    );
    expect(find.text('Report AI-generated content'), findsNothing);
    expect(
      find.text('Report email opened. Tap Send to submit.'),
      findsOneWidget,
    );
  });

  testWidgets('keeps the dialog open when no email app can be opened', (
    tester,
  ) async {
    final launcher = _RecordingLauncher(result: false);
    await tester.pumpWidget(
      _app(
        ReportContentButton(
          content: ReportableContent.wordExplanation(_explanation()),
          launcher: launcher,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open email'));
    await tester.pumpAndSettle();

    expect(launcher.opened, isNotNull);
    expect(
      find.text(
        'Could not open your email app. Your report was not submitted.',
      ),
      findsOneWidget,
    );
    expect(find.text('Report AI-generated content'), findsOneWidget);
  });
}
