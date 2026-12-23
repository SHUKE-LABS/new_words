import 'package:flutter/material.dart';
import 'package:new_words/features/settings/presentation/language_selection_dialog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:provider/provider.dart';

/// Asks an account created by Google or Apple sign-in for its two languages.
///
/// `AuthWrapper` shows this instead of the main menu while
/// [AuthProvider.needsLanguageSetup] is true, so the choice cannot be skipped;
/// the only other way out is signing out.
/// Completion comes from the server-backed flag, so an intentional en/en pair
/// is valid and does not keep this screen open.
class LanguageSetupScreen extends StatelessWidget {
  const LanguageSetupScreen({super.key});

  /// The supported language code that matches the device language. A code the
  /// server does not support falls back to English inside the dialog.
  static String nativeLanguageFor(Locale locale) {
    if (locale.languageCode != 'zh') return locale.languageCode;
    final traditional =
        locale.scriptCode == 'Hant' ||
        (locale.scriptCode == null &&
            const {'TW', 'HK', 'MO'}.contains(locale.countryCode));
    return traditional ? 'zh-TW' : 'zh-CN';
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: LanguageSelectionDialog(
          title: localizations.chooseLanguagesTitle,
          currentNativeLanguage: nativeLanguageFor(
            View.of(context).platformDispatcher.locale,
          ),
          currentLearningLanguage: 'en',
          onLanguagesSelected: auth.completeLanguageSetup,
          onSignOut: auth.logout,
        ),
      ),
    );
  }
}
