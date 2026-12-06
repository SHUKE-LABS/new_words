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
      '5. Your Rights',
      '6. Contact Information',
      '7. Policy Updates',
    ]) {
      expect(find.text(title), findsNWidgets(2));
    }

    expect(find.text('Last Updated: December 15, 2024'), findsOneWidget);
    expect(find.text('Email: newwords.via.stories@gmail.com'), findsOneWidget);
    expect(
      find.text('Website: https://newwords.shukebeta.com'),
      findsOneWidget,
    );
  });
}
