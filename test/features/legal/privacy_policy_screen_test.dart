import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/features/legal/presentation/privacy_policy_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/theme/new_words_theme.dart';

void main() {
  testWidgets('renders every policy section and unchanged contact details', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: newWordsTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PrivacyPolicyScreen(),
      ),
    );

    expect(find.text('Table of Contents'), findsOneWidget);
    for (final title in const [
      '1. Information We Collect',
      '2. How We Use Information',
      '3. Data Storage and Security',
      '4. Third-Party Services',
      '5. AI Content Reports',
      '6. Your Rights',
      '7. Contact Information',
      '8. Policy Updates',
    ]) {
      expect(find.text(title), findsNWidgets(2));
    }

    expect(
      find.text(
        'When you choose Report on AI-generated content, the app opens a '
        'pre-filled email in your mail app. The draft includes the generated '
        'text and any optional note you add. After you review it and tap Send, '
        'your mail app sends it from your email address to '
        'newwords.via.stories@gmail.com. We use submitted reports to review AI '
        'output.',
      ),
      findsOneWidget,
    );

    expect(
      find.text(
        'The words and texts you enter for an explanation or story, together '
        'with your language choices, are sent to AI providers (OpenAI and '
        'OpenRouter) that generate the result. Your name, email address, and '
        'account ID are not sent. Do not enter private information.',
      ),
      findsOneWidget,
    );

    expect(
      find.textContaining(
        'Delete your account, word list, progress, favorites and settings '
        'permanently',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'You can permanently delete your account, word list, progress, '
        'favorites and settings in the app. AI-written stories and '
        'explanations stay, with nothing that links them to you.',
      ),
      findsOneWidget,
    );

    expect(find.text('Last Updated: December 25, 2026'), findsOneWidget);
    expect(find.text('Email: newwords.via.stories@gmail.com'), findsOneWidget);
    expect(
      find.text('Website: https://newwords.shukebeta.com'),
      findsOneWidget,
    );
  });

  test('web policy states the same deletion terms and date as the app', () {
    final html = File(
      'web/privacy-policy/index.html',
    ).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');
    final english = lookupAppLocalizations(const Locale('en'));

    expect(html, contains('<strong>Last Updated:</strong> December 25, 2026'));
    expect(html, contains('<li> ${english.deleteYourAccount} </li>'));
    expect(html, contains('<p> ${english.accountDeletionDescription} </p>'));
  });
}
