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
      find.text(
        'On Android and iOS, Speak uses the microphone only while you practise '
        "speaking. Your device's speech recognizer turns your speech into text "
        'and may send the audio to the platform vendor (such as Google or '
        'Apple). NewWords does not upload the audio. The recognized text is '
        'used on your device to score your practice; NewWords does not store '
        'or upload it.',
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

    expect(find.text('Last Updated: December 27, 2026'), findsOneWidget);
    expect(find.text('Email: newwords.via.stories@gmail.com'), findsOneWidget);
    expect(
      find.text('Website: https://newwords.shukebeta.com'),
      findsOneWidget,
    );
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('discloses sign-in data and Discover visibility in $locale', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: newWordsTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PrivacyPolicyScreen(),
        ),
      );

      final texts = lookupAppLocalizations(locale);
      expect(texts.externalSignInData, contains('Google'));
      expect(texts.externalSignInData, contains('Apple'));
      expect(texts.appleRefreshToken, contains('Apple'));
      expect(find.text(texts.externalSignInData), findsOneWidget);
      expect(find.text(texts.appleRefreshToken), findsOneWidget);
      expect(texts.storiesShownInDiscover, contains(texts.discoverTab));
      expect(find.text(texts.storiesShownInDiscover), findsOneWidget);

      if (locale.languageCode != 'en') {
        final english = lookupAppLocalizations(const Locale('en'));
        expect(texts.externalSignInData, isNot(english.externalSignInData));
        expect(texts.appleRefreshToken, isNot(english.appleRefreshToken));
        expect(
          texts.storiesShownInDiscover,
          isNot(english.storiesShownInDiscover),
        );
      }
    });
  }

  test('web policy matches the app on its shared disclosures and date', () {
    final html = File(
      'web/privacy-policy/index.html',
    ).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');
    final english = lookupAppLocalizations(const Locale('en'));

    expect(html, contains('<strong>Last Updated:</strong> December 27, 2026'));
    expect(html, contains('<p> ${english.speakPrivacyDescription} </p>'));
    expect(
      html,
      contains(
        '<li>${english.passwordEncrypted}</li> '
        '<li> ${english.externalSignInData} </li> '
        '<li> ${english.appleRefreshToken} </li>',
      ),
    );
    expect(html, contains('<li> ${english.storiesShownInDiscover} </li>'));
    expect(html, contains('<li> ${english.deleteYourAccount} </li>'));
    expect(html, contains('<p> ${english.accountDeletionDescription} </p>'));
  });
}
